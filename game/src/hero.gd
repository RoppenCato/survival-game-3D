class_name Hero
extends Node3D
## He whom the player moves: how he goes, turns, jumps, dodges, swims and sits, and how all of it looks. The numbers are the browser version's, which Robin has played.
##   - the keys answer in the same frame: full speed at once, a dead stop at once; only the body's turning and the movements are eased, never where he is;
##   - he runs the way the keys point from where the player looks and turns that way; when `facing` he keeps his face to what he looks at and his legs go any way;
##   - a jump is a clean arc that keeps the way it began, and he lands running; he keeps to the ground going downhill and slides along what he meets.
## He reads Main.it.hands, never the keyboard. What he strikes and who strikes him is src/fight.gd's, which sets `stance`, `reach`, `hold`, `facing` ... anew each frame before
## `tick` (docs/state/figures.md, "The hero").

## The pace is Robin's wish of 2026-12-28 ("i was running way too fast overall"): until then run 6.1, sprint 8.4, load 4.2, back 3.9, swim 3.9. Beasts and men were slowed with him.
const MOVE := {"guard": 2.2, "load": 3.3, "haul": 5.2, "dash": 11.5, "run": 4.4, "sprint": 6.8, "walk": 1.6, "back": 3.0, "sneak": 1.6, "stoop": 1.7, "swim": 2.9, "g": 17.6, "jump": 7.0, "r": 0.32}
const RUNS := 3.6                ## from this on he runs, and is heard running
const SPRINTS := 5.8             ## and from this on he sprints: breath, a long stride, his body forward
const DASH_T := 0.34
const SLIDES := 2.6              ## how fast he slides off what is too steep to stand on (Tops.STEEP)
## Where in its round each of these begins, so that one passes into the other on the same foot.
const GO := {"walk": 0.98, "jog": 0.95, "run": 0.94}
const SIDE_ON := 1.25              ## the archer's hips on the move, off the way to his mark, in radians; standing 1.58
const TIPS := 0.085                ## and so far he leans the way he goes
const CREPT := 0.20                ## so much lower are his hips when he sneaks with the bow drawn
const TRACK_OF := {"pickup": "pick", "interact": "pull", "overhead": "knock"}
const LIE := {"R": {"p": Vector3(-0.33, 0.86, 0.02), "y": Vector3(0.10, 0, 1), "x": Vector3(-0.12, -1, 0), "k": 8.0, "out": 0.2}, "L": {"p": Vector3(0.05, 1.03, 0.155), "y": Vector3(0.15, 1, 0), "x": Vector3(-1, 0.15, -0.12), "k": 8.0}}

# ---- where he is
var p := Vector3.ZERO            ## his feet
var v := Vector3.ZERO
var yaw := 0.0                   ## the way he faces: he looks along (sin, cos)
var drawn := 0.0                 ## the height he is shown at: his feet's, smoothed over steps
var ground := true
var swim := false
var stoops := false        ## a low roof over him, in the cave's cracks: he goes bent, slowly
var hill := 0.0                 ## how steeply it goes up (or down, under nought) the way he goes
var wet := 0.0                   ## how deep he stands
var speed := 0.0                 ## how fast he means to go
var clip := "idle"               ## what his legs do
var deck := -1e9                 ## the floor or the stair under him, if there is one
var on: Tops.Stone = null        ## the rock, the boat or whatever it is he stands on, if it is neither ground nor floor
var slide := Vector2.ZERO        ## he stands on something too steep to stand on, and slides so fast down it
var jam := Tops.NONE             ## he came down between two things too close for him: he stands on the lower of them

# ---- what others set
var facing := false              ## he keeps his face where the player looks, or to `at`
var at: Variant = null           ## the way he turns for a blow or a guard
var turn_to: Variant = null      ## the way he turns while an act goes on
var stance: Body.Pose = null     ## a pose held: Strokes.POSE.wall ...
var reach := {"R": null, "L": null}   ## a hand led somewhere (Body.reach_r)
var hold := {}                   ## a movement held by the body: {name, rate, at (a place in it), full (the legs too, when he stands), k}
var twist := 0.0
var pitch := 0.0
var look: Variant = null         ## what he looks at, in the world
var mate: Variant = null         ## the face of the one he talks with (src/view.gd)
var alert := false               ## something near means him harm
var guarding := false            ## the guard is up
var shove: Variant = null        ## what pushes him, metres a second
var step: Variant = null         ## he is carried so for a moment: {x, z, t}
var fixed: Variant = null        ## he sits, lies or rows: {x, y, z, yaw, tilt, roll, clip, rate, at, lie, k}; arms: he may use the bow where he stands; feet: Body.feet; look: what he looks at
var down := false                ## he has fallen
var heavy := false               ## he carries something big
var one := {}                    ## the act under way
var dash := {}
var want_dash := false           ## set by the key, cleared here
var aloud := true                ## his feet are heard

# ---- his gear
var fig: Fig
var body: Body
var wear := {}
var in_hand := {}                ## what is where: "R", "L", "arm", "back", "shieldBack", "hip", "hipR", "quiverHip"
var held := {}                   ## and the thing itself, for what a hand or the belt has; the shield and the quiver are the sling's
var sling: Sling                 ## the shield on its way between his arm and his back
var slung := false               ## it is on his arm by the rules (in_hand), but he has put it on his back to have both hands for his work
var fist := false                ## his hands are closed though they hold nothing
var palm := {"R": "open", "L": "open"}
var torch_on := false
var lamp := OmniLight3D.new()
var flame: Node3D
var hang: Hang
var trail: MeshInstance3D
var bow_q := Quaternion()        ## how the archer's chest stands to his mark
var bow_high := 0.95             ## and how high his hips are

# ---- how he is shown
var real := 0.0
var off := 0.0                   ## his hips aside of the way he faces, and his legs aside of his hips
var leg := 0.0
var lean := 0.0
var tilt := 0.0
var sink := 0.0
var turned := 0.0
var land := 0.0
var air := 0.0
var jumped := false
var still := false               ## he sprang from a stand
var leapt := 0.0
var _arc := 0.0                  ## how far on its way his leap is: 0.5 at the top, 1 as he meets the ground
var lead := 1.0
var gait := 0.0
var going := false
var stands := true
var fast := false
var backing := false
var stuck := 0.0
var got := 1.0
var rung := false                ## he is on a ladder
var climbs := false
var _was_y := 0.0
var _bow := 0.0
var _long := 1.0
var _tipped := 0.0               ## his hips tipped forward for the sprint, in degrees
var _sidles := 0.0               ## he goes with the bow drawn: sideways, 0 to 1
var _tips := Vector3.ZERO
var _bides := 0.0                ## his bow is up: his hips stay where he is as he sets off and stops, 0 to 1
var _crept := 0.0                ## and are so much lower, for he sneaks
var _ducks := 0.0                ## so far down he stands to his work or on guard under a low roof
var _glance := 0.0
var _wing := 0.0
var _bend := 0.0
var _dashed := 9.0
var _hopped := false
var _idle := 7.0
var _wink := 3.0
var _lids := 0.0
var _brow := 0.0
var _grit := 0.0
var _paces := 0.0
var _side := 1.0
var _key0: Variant = null
var _fresh := 0.0
var _hot := false
var _both := false
var _under_it := false           ## the shield hangs over his hair and his cloak
var _hush := 0.0                 ## so much less his arms swing for its sake as he goes, 0 to 1
var _loose := {}                 ## how far each of their links may bend when it does not
var _up := 0.0                   ## how long the shield has been up
var _empty := false              ## what he threw has left his hand, and he has no other in it yet
var _work := 0.0                 ## so long yet he keeps the shield on his back after a blow of the hammer
var _lies := 0.0
var _low := 0.0                  ## and so long he has gone bent under a low roof
var _shown := Body.Pose.new()    ## the pose of a stroke, or of the air

func start(_things: Things, at_: Vector3) -> void:
	fig = Fig.person({"file": "hero"})
	fig.split()
	add_child(fig)
	fig.top_level = true
	var cloth := Fig.src("wardrobe")
	for n: String in fig.S.meshes: fig.put_on(n, fig.S)
	for n: String in cloth.meshes: fig.put_on(n, cloth)
	for n: String in ["R", "L", "arm"]: fig.place(n)
	body = Body.new(fig)
	fig.body = body
	body.steps = Body.Footwork.new(body)
	fig.over = true
	sling = Sling.new(fig)
	hang = Hang.new(fig)
	for l in hang.hair: _loose[l] = l.most
	for chain: Array in hang.capes: for l: Hang.Link in chain: _loose[l] = l.most
	_calm_hit()
	_archer()
	dress({})
	trail = _wake()
	add_child(trail)
	lamp.light_color = Color("ff9a4a")
	lamp.omni_range = 22.0
	lamp.omni_attenuation = 1.2
	lamp.light_energy = 0.0
	lamp.top_level = true
	add_child(lamp)
	place(at_, atan2(-9.0 - at_.x, 17.0 - at_.z))

## Set down somewhere else, at once.
func place(to: Vector3, way: float) -> void:
	p = Vector3(to.x, maxf(to.y, floor_at(to.x, to.z, to.y + 0.3)), to.z)
	drawn = p.y
	v = Vector3.ZERO
	yaw = way
	ground = true
	dash = {}
	step = null
	shove = null
	body.foot_l.away = true
	body.foot_r.away = true

## The movement of being struck staggers off two metres on its own: the shove carries him, not the movement.
func _calm_hit() -> void:
	var c: Fig.Clip = fig.S.clips.hit
	if c.has_meta("calm"): return
	c.set_meta("calm", true)
	for i in c.p.size(): c.p[i] = c.p[0].lerp(c.p[i], 0.12)

## How the archer's chest stands to his mark, out of the movement: it is held there whatever his legs do.
func _archer() -> void:
	var c: Fig.Clip = fig.S.clips.bow_draw
	var o := int((c.n - 1) * 0.97) * fig.S.own
	var q := Quaternion()
	for i in [Body.HIPS, Body.SPINE, Body.SPINE1, Body.SPINE2]:
		var w := c.q[o + i]
		q *= Quaternion(w.x, w.y, w.z, w.w)
	bow_q = (q * body.back[Body.SPINE2]).normalized()
	bow_high = c.p[int((c.n - 1) * 0.97)].y

# ---------------------------------------------------------------- what he wears and holds

## w: {tunic, trousers, shoes, hood, cloak, hands}: the names of the items he has on, and tunic_dye and so on what they are dyed. Nothing: the ragged shirt and shorts he woke in.
func dress(w: Dictionary) -> void:
	wear = w
	var wolf: bool = w.get("tunic") == "wolfTunic"
	var on := {"shirt": not w.get("tunic"), "bare": not w.get("tunic"), "tunic": w.get("tunic") == "tunic", "wolfTunic": wolf, "wrap": not w.get("hands") and (not w.get("tunic") or w.get("tunic") == "tunic"), "shorts": not w.get("trousers"), "legs": not w.get("trousers"),
		"trousers": w.get("trousers") == "trousers", "shoes": w.get("shoes") == "shoes", "feet": not w.get("shoes"), "wolfHood": w.get("hood") == "wolfHood", "wolfCloak": w.get("cloak") == "wolfCloak", "bearCape": w.get("cloak") == "bearCape",
		"baldric": in_hand.get("back"), "loop": in_hand.has("hip") and not sheathed(in_hand.hip)}
	for n: String in on: fig.parts[n].visible = true if on[n] else false
	# and what came with chapter 2, put on him when it is first worn
	for n: String in _garb: fig.parts[n].visible = false
	fig.sleeve = 0.0
	for g: String in ["tunic", "trousers", "shoes", "hood", "cloak", "hands"]:
		var P: Dictionary = Garb.PIECE.get(w.get(g), {})
		fig.sleeve += P.get("sleeve", 0.0)
		for n: String in P.get("on", []):
			if not _garb.has(n):
				_garb.append(n)
				fig.put_on(n)
			fig.parts[n].visible = true
		if P.has("dye"): fig.tint(P.dye[0], Garb.colour(w.get(g + "_dye", P.dye[1])))
		if P.has("also"):      # a hood's cape is out of sight under a cloak, and the folds lie on its collar
			fig.tint(P.also, Garb.colour(w.get(g + "_dye", P.dye[1])))
			fig.parts[P.also].visible = not w.get("cloak")
	var H: Dictionary = Garb.PIECE.get(w.get("hood"), {})
	for n: String in ["body", "face"]: fig.parts[n].mesh = Fig.helmed(fig.S.meshes[n], H.has("curtain")) if H.has("helm") else fig.S.meshes[n]
	var glove: bool = w.get("hands") == "furGloves"
	for n: String in ["armL", "armR", "fistL", "fistR", "looseL", "looseR"]:
		fig.tint(n, Color(0.50, 0.46, 0.44) if glove else Color.WHITE)
		fig.parts[n].set_instance_shader_parameter("swell", 0.0035 if glove else 0.0)
	var thick: bool = Garb.PIECE.has(w.get("tunic"))
	if w.get("cloak"): for n: String in [w.cloak, w.cloak + "_trim"]: if fig.parts.has(n): fig.parts[n].set_instance_shader_parameter("swell", 0.012 if thick else 0.0)      # and lies outside his mail, its woven edge with it
	hang.sleeve = fig.sleeve
	hang.coat = {"reindeerCoat": 0.045, "trollCoat": 0.045}.get(w.get("tunic"), 0.02) if thick else 0.0
	hang.between = w.get("cloak") in ["woolCloak", "jarlCloak"]      # wide cloths: held off him between their chains too
	for n: String in ["baldric", "loop"]: fig.parts[n].set_instance_shader_parameter("swell", 0.014 if thick else 0.0)
	if w.get("hood") == "woolHood":      # it lies outside his coat, on his cloak's collar, and out of sight under one of fur
		if w.get("cloak") == "jarlCloak": fig.parts.woolHood.visible = false
		for n: String in ["woolHood", "woolHood_cape"]: fig.parts[n].set_instance_shader_parameter("swell", (0.010 if thick else 0.014 if wolf else 0.006 if w.get("tunic") else 0.0) + (0.006 if w.get("cloak") else 0.0))
	if not w.get("cloak"): hang.still_capes()
	hides = true if w.get("hood") and (H.is_empty() or H.has("tuck")) else false
	hang.tuck(hides)
	_out()
	fists()

var hides := false                 ## his hair is out of sight in a hood that is up
var _garb: Array[String] = []      ## the meshes of the newer clothes that he has had on

const SHEATH := {"ironSword": "scabbard", "plainSword": "scabbard", "waveSword": "scabbardBronze", "jarlSword": "scabbardJarl", "seax": "sheathSeax", "shortSeax": "sheathSmall", "tuskDagger": "sheathTusk"}      ## what each blade is worn in; it lies as the blade does (tools/sculpt/scabbards.py)
const OUT := {"wolfTunic": 0.030, "paddedCoat": 0.026, "lamellarCoat": 0.035, "mailShirt": 0.031, "mailCoat": 0.040, "jarlCoat": 0.044, "reindeerCoat": 0.038, "trollCoat": 0.056}      ## how much further out a thick coat holds what hangs at his belt (measured on the coats)
const SLUNG := ["arm", "shieldBack", "shieldLow", "back", "quiverHip"]
const WORK := 0.5                ## seconds the shield stays on his back after the last blow of the hammer
const CREEPS := 0.18             ## and so long he has gone bent under a low roof before it goes there

## Whether the shield is on his arm, and the hand under it not free.
func bears() -> bool:
	return in_hand.has("arm") and not slung

## The shield goes on his back while he hammers, for then he needs both hands, and as he goes bent under the cave's low roofs (Robin, 2026-12-29: "The left arm/shield acts weird in caves when crawling"), and home to his arm when he guards, when a foe is near, or when he has done. The rules do not know of it: a blow is caught as
## ever, and the shield is there by then. The axe and the pick are one hand's when he has it (Strokes.CHOP_ONE; Robin, 2026-12-28: "When wielding axe with shield it should be in one hand").
func _stow(dt: float, o: Dictionary) -> void:
	var T := Strokes.TRACK
	var work: bool = o.get("track") != null and is_same(o.track, T.knock)
	if work: _work = WORK
	elif guarding or o.has("blow") or o.has("bash") or o.get("hurt") or down or alert: _work = 0.0
	else: _work = minf(_work, 0.5) - dt      # half a second: it does not go to and fro between two blows
	_low = minf(_low + dt, CREEPS) if stoops else 0.0
	if _low >= CREEPS and not (guarding or alert or Fight.wind > 0.0 or o.has("blow") or o.has("bash") or o.get("hurt") or down): _work = WORK
	var on := in_hand.has("arm") and _work > 0.0 and not guarding
	if on != slung:
		slung = on
		fists()
	var back: bool = slung or in_hand.has("shieldBack") or in_hand.has("shieldLow")
	var S := sling
	S.want(S.shield, in_hand.get("arm", in_hand.get("shieldBack", in_hand.get("shieldLow", ""))), back, dt, Sling.TO_BACK if back else Sling.AT_ONCE if guarding or alert else Sling.TO_ARM)
	var q: String = in_hand.get("back", in_hand.get("quiverHip", ""))
	S.want(S.quiver, q, in_hand.has("quiverHip") or slung, dt, Sling.TO_BACK)
	fig.parts.baldric.visible = q != "" and S.quiver.u < 0.5
	var under: bool = S.shield.node != null and S.shield.u > 0.3
	if under != _under_it:      # his braids lie between it and his neck, and do not fly out through the boards
		_under_it = under
		_press(under)
	S.pad = Vector2(0.065, -0.09) if wear.get("cloak") else Vector2.ZERO
	_lies = toward(_lies, 1.0 if stoops else 0.0, 6.0, dt)
	S.pad += Vector2(-0.075, 0.30) * _lies      # it lies on his back as he goes bent, its foot in to him, and hangs there no longer

## What hangs down his back lies under the shield when it is there: his braids do not fly out through the boards, and of a cloak only the end below its rim swings freely.
func _press(on: bool) -> void:
	for l in hang.hair: l.most = 0.12 if on else _loose.get(l, l.most)
	for chain: Array in hang.capes:
		for l: Hang.Link in chain: l.most = [0.10, 0.12, 0.55][l.i] if on else _loose.get(l, l.most)
	hang.weight = 1.0 if on else 0.0

## A thing put in a hand ("R", "L"), on the arm ("arm", the shield), or stowed on him: "back" and "quiverHip" (the quiver), "shieldBack", "hip" (what has a haft or a blade; "plainSword+scabbard" a blade in its scabbard, "scabbard" the scabbard alone), "hipR" (the axe beside it). null empties it.
func give(where: String, model: Variant) -> void:
	var n: String = model if model else ""
	if in_hand.get(where, "") == n: return
	if n: in_hand[where] = n
	else: in_hand.erase(where)
	if where in SLUNG:       # hung on him by the sling, that carries them from one place to the other
		if where == "back": fig.parts.baldric.visible = n != ""
		fists()
		return
	var m := fig.hold(where, n)
	if m: held[where] = m
	else: held.erase(where)
	if where == "hip": fig.parts.loop.visible = n != "" and not sheathed(n)
	if where == "hipR": fig.hold("ringR", "beltRing" if n else "")
	if where in ["hip", "hipR"]: _out()
	fists()

## Whether this is a blade in its scabbard, or the scabbard alone: it hangs by its own straps, not in the ring.
static func sheathed(n: String) -> bool: return n.contains("scabbard") or n.contains("sheath")

## What is heavy at its end hangs by its head, the haft down.
static func by_head(n: String) -> bool:
	return n == "morningStar" or ["axe", "pick", "cudgel", "adze", "mace"].any(func(q: String) -> bool: return n.containsn(q))

## What hangs at his belt lies outside his coat; and under a cloak it hangs steeper and further forward, before the cloak's edge and not through it.
func _out() -> void:
	var cloak: bool = wear.get("cloak") != null
	for w in ["hip", "hipR", "ringR"]:
		if not fig.held.has(w): continue
		var m: Node3D = fig.held[w]
		var up := 0.0
		if by_head(in_hand.get(w, "")): up = (m as MeshInstance3D).mesh.get_aabb().end.y - 0.03
		var side := 1.0 if w == "hip" else -1.0
		var fore: float = 0.0 if not cloak else 0.055 if w == "hip" else 0.085
		var flare: float = {"mailCoat": 0.075, "jarlCoat": 0.045, "paddedCoat": 0.03, "reindeerCoat": 0.03, "trollCoat": 0.03}.get(wear.get("tunic"), 0.0)      # a long coat goes out below
		m.transform = Transform3D(Basis(Vector3.RIGHT, side * flare) * Basis(Vector3.BACK, 0.0 if not cloak else -0.32 if w == "hip" else -0.50) * Basis(Vector3.RIGHT, PI if up > 0.0 else 0.0), Vector3(0.91 * fore, up - 0.42 * fore, OUT.get(wear.get("tunic"), 0.0) * side))

## Each hand has three shapes, one shown: round what it holds, or as `palm` says ("open", "loose", "fist").
func fists() -> void:
	for s in ["R", "L"]:
		var full: bool = fist or in_hand.has(s) and not (_empty and s == "R") or s == "L" and (bears() or _both or sling.busy())
		var k: String = "fist" if full else palm[s]
		fig.parts["arm" + s].visible = k == "open"
		fig.parts["loose" + s].visible = k == "loose"
		fig.parts["fist" + s].visible = k == "fist"

func grasp(s: String, k: String) -> void:
	if palm[s] == k: return
	palm[s] = k
	fists()

## One act: the movement's stretch `from` to `to` (parts of its length) in `dur` seconds, `on` called at `hit` (a part of the act), `done` at its end. More: track (a stroke out of
## Strokes.TRACK over his movements), root (he stands still for it), slow (his speed meanwhile), k, body, chest, kin, soft, stay, face, blow, up, ease.
func act(name_: String, o := {}) -> Dictionary:
	one = {"name": name_, "from": 0.0, "to": 1.0, "dur": 0.6, "hit": 0.5, "t": 0.0, "k": 22.0}
	one.merge(o, true)
	if one.get("track") is String: one.track = Strokes.TRACK[one.track]
	if one.has("bash") and in_hand.get("L") == "torch": one.track = Strokes.TRACK.brand
	if in_hand.has("arm") and name_ in ["chop", "mine"]: one.track = Strokes.TRACK[name_ + "_one"]
	if name_ == "leapStab" and in_hand.get("R") == "longSword": one.track = Strokes.TRACK.leapLong
	if one.get("root") and not one.get("track") and TRACK_OF.has(name_):
		one.track = Strokes.TRACK[TRACK_OF[name_]]
		one.from = 0.0
		one.to = 1.0
	return one

## Whether the act under way has this mark.
## He runs with something big on his shoulders: slower than his sprint, and it costs twice the breath.
func hauls() -> bool: return ground and not swim and speed > MOVE.load + 0.5 and _slowed()

## Whether what he carries slows him: not with Bear strength, nor a beast of a kind he has cut up so many of (Fight.light).
func _slowed() -> bool: return heavy and not Runes.on("strong") and not Fight.light()

func is_(n: String) -> bool:
	return one.has(n) and one[n]

# ---------------------------------------------------------------- the ground under him

static func toward(a: float, b: float, k: float, dt: float) -> float:
	return b + (a - b) * exp(-k * dt)

static func _or(q: Variant, else_: float) -> float:
	return float(q) if q != null else else_

## The floor of a house over the ground there.
static func _boards(x: float, z: float) -> float:
	if absf(x) < 4.5 and z > 19.5 and z < 28.5 and Waters.at_home(): return 0.1
	return 0.09 if Houses.room_at(x, z) != null else 0.0

## The floor, the deck, the trunk or the ground at a place, for one who stands at the height y.
func floor_at(x: float, z: float, y := p.y, up := Tops.STEP) -> float:
	var g := Land.height(x, z) + _boards(x, z)
	g = maxf(g, maxf(maxf(Build.footing(x, z, y), Ship.deck(x, z, y)), Frost.top(x, z, y)))   # what he has built, the jetties and lofts that stand, and the winter's ice
	g = maxf(g, Tops.floor_at(x, z, y, up))
	return g

func _under(x: float, z: float) -> float:
	return floor_at(x, z, p.y + 0.25, 0.05) - (Rime.DEEP * Rime.sunk if Rime.on else 0.0)      # of the things about his feet only what is no higher than his shin: they do not climb the mast he stands by

# ---------------------------------------------------------------- one frame

func tick(dt: float) -> void:
	var I: Hands = Main.it.hands
	real = dt / 0.03 if dt < 0.0016 else dt    # a blow that lands holds his time an instant (src/fight.gd)
	if shove is Dictionary: shove = Vector3(shove.x, 0, shove.z)
	if fig.cover and not (fixed and fixed.get("lie")): Bedclothes.off(fig)
	if fixed != null:
		_fixed(dt)
		return
	var fwd := (1.0 if I.k.w or I.auto else 0.0) - (1.0 if I.k.s else 0.0)
	var side := (1.0 if I.k.d else 0.0) - (1.0 if I.k.a else 0.0)
	if Fish.takes():      # they lead the fish
		fwd = 0.0
		side = 0.0
	var eye: float = Main.it.view.yaw
	var face: bool = facing or is_("face") or turn_to != null and not one.is_empty()
	var rooted: bool = is_("root") or down
	if rooted: I.jump = false
	var g0 := Land.height(p.x, p.z)
	var lv := Sea.over(p.x, p.z, g0)
	Tops.tick(p)
	var dry := deck > g0 + 0.05 and (deck > lv - 0.05 or on != null and on.node != null)      # in a boat he is dry, though her boards lie under the water's face
	wet = 0.0 if dry else maxf(0.0, lv - g0)
	var sea := wet > (0.90 if swim else 1.22) and p.y < lv - 0.6
	if I.sneak_on and (I.k.shift or sea): I.sneak_on = false
	stoops = Cave.low(p, yaw) and not sea
	if stoops:
		I.jump = false
		want_dash = false
	var back := fwd < 0.0 and face
	var base: float = MOVE.swim if sea else RuneUtility.creep(MOVE.sneak) if I.sneak_on else (MOVE.haul if I.k.shift and I.wind else MOVE.load) if _slowed() else MOVE.guard if facing else MOVE.back if back else MOVE.walk if I.walk_on and not I.k.shift else MOVE.sprint if I.k.shift and I.wind else MOVE.run
	var sp := base * float(one.get("slow", 1.0)) if fwd != 0.0 or side != 0.0 else 0.0
	if not sea: sp *= RuneGathering.quick()
	if stoops: sp = minf(sp, MOVE.stoop)
	elif Cave.inside() and not sea: sp *= Cave.PACE
	if heavy: sp *= RaidLoot.drag()
	if rooted: sp = 0.0
	# on a ladder he climbs, he does not run
	rung = ground and deck > g0 + 0.2 and Build.slabs and Build.slabs.any(func(q): return absf(q.y - p.y) < 0.1 and Things.on_slab(q, p.x, p.z) < INF)
	if rung:
		sp = minf(sp, 0.8)
		if dt > 0.0: climbs = p.y > _was_y + 0.0005 or p.y > _was_y - 0.0005 and climbs
	_was_y = p.y
	if not sea and wet > 0.35: sp *= 1.0 - 0.45 * minf(1.0, (wet - 0.35) / 0.8)
	var w := Vector3.ZERO
	if sp > 0.0: w = (Vector3(sin(eye), 0, cos(eye)) * fwd + Vector3(-cos(eye), 0, sin(eye)) * side).normalized()
	var rises := (Land.height(p.x + w.x * PACE, p.z + w.z * PACE) - g0) / PACE if sp > 0.0 and ground and not dry and not sea else 0.0
	hill = toward(hill, clampf(rises, -1.6, 1.6), 9.0, dt)
	sp *= 1.0 - 0.38 * smoothstep(0.85, STEEP, hill)      # the steepest he takes with shorter strides, not at a stop
	w *= sp
	var meant := w
	# the dash: a third of a second the way the keys point, or back from what he faces
	if want_dash and ground and not sea and dash.is_empty() and not heavy and not rooted:
		var a := atan2(w.x, w.z) if sp > 0.0 else yaw + PI
		dash = {"t": 0.0, "x": sin(a), "z": cos(a), "back": sp == 0.0, "hop": sp == 0.0 or face and cos(a - yaw) < 0.4, "k": RuneUtility.slide()}
		one = {}
		I.sneak_on = false
	want_dash = false
	if not dash.is_empty():
		dash.t += dt
		if dash.t > DASH_T: dash = {}
		else: w = Vector3(dash.x, 0, dash.z) * MOVE.dash * float(dash.get("k", 1.0)) * (1.0 - 0.62 * dash.t / DASH_T)
	if step != null:
		step.t -= dt
		if not dash.is_empty() or step.t < -dt: step = null
		else: w = Vector3(step.x, 0, step.z)
	if shove != null:
		w += Vector3(shove.x, 0, shove.z)
		shove *= exp(-7.0 * dt)
		if shove.length() < 0.2: shove = null
	_turn(dt, face, w, sp, eye)
	if ground or swim or step != null:      # (a blow struck in the air carries him to whom it is meant for)
		v.x = w.x
		v.z = w.z
	elif still:      # a jump keeps the way it began; a jump on the spot may be nudged
		v.x = w.x * 0.45
		v.z = w.z * 0.45
	if I.jump and (ground or swim):
		v.y = 4.2 if swim else float(MOVE.jump) * Meals.leap()
		if not swim: Play.tire(Meals.JUMP)
		ground = false
		still = sp == 0.0
		air = 0.0
		jumped = true
		leapt = minf(1.25, Vector2(w.x, w.z).length() / float(MOVE.run))
		_arc = 0.0
		lead = -1.0 if gait > 0.25 and gait < 0.75 else 1.0
		I.sneak_on = false
		Snd.say("jump", 0.8)
	I.jump = false
	var was := p
	_go(dt, dry)
	_stand(dt, Vector2(v.x, v.z).length() * dt)
	_steps(dt, sp)
	Frost.tick(dt, self)
	_show(dt, I, face, back, fwd, side, sp, was, meant)

func _turn(dt: float, face: bool, w: Vector3, sp: float, eye: float) -> void:
	var to := yaw
	if turn_to != null and not one.is_empty(): to = turn_to
	elif face: to = at if at != null else eye
	elif not dash.is_empty(): to = yaw if dash.back else atan2(w.x, w.z)
	elif mate != null and speed < 0.2 and one.is_empty() and stance == null:   # he turns to the one he talks with, if they stand well to his side
		var at := atan2(mate.x - p.x, mate.z - p.z)
		if absf(angle_difference(yaw, at)) > 0.5: to = lerp_angle(yaw, at, 0.35)
	elif sp > 0.0: to = atan2(w.x, w.z)
	var d := angle_difference(yaw, to) * (1.0 - exp(-(34.0 if is_("blow") else 22.0 if face else 15.0) * dt))
	yaw = wrapf(yaw + d, -PI, PI)
	if dt > 0.0: turned = toward(turned, d / dt, 8.0, dt)

## Where he goes, in steps no longer than a hand, sliding along what he meets.
func _go(dt: float, dry: bool) -> void:
	var r0: float = MOVE.r
	var far := Vector2(v.x, v.z).length() * dt
	if far < 1e-6: far = 0.0
	var n := maxi(1, ceili(far / 0.12))
	var walls := Things.walls_near(p.x, p.z)
	var up: float = Tops.STEP if ground or v.y > 0.0 else Tops.HOP
	var roof := on != null and on.name.begins_with("bR")      # he goes about on a roof: the walls under it are none of his
	jam = Tops.NONE
	for i in n:
		var nx := p.x + (v.x + slide.x) * dt / n
		var nz := p.z + (v.z + slide.y) * dt / n
		for k in 3:
			var hit := false
			for q in Things.near(nx, nz):
				var r: float = q[2] + r0
				var dx: float = nx - q[0]
				var dz: float = nz - q[1]
				var d2 := dx * dx + dz * dz
				if d2 < r * r and p.y < q[3] - 0.35 and not p.y + 1.7 < q[4] and not Tops.stands_for(q):
					var d := maxf(0.01, sqrt(d2))
					nx = q[0] + dx / d * r
					nz = q[1] + dz / d * r
					hit = true
			for q in walls:
				if p.y > q[5] - 0.3 or p.y + 1.7 < q[6] or q.size() > 8 or roof: continue
				var ex: float = q[2] - q[0]
				var ez: float = q[3] - q[1]
				var t := clampf(((nx - q[0]) * ex + (nz - q[1]) * ez) / maxf(0.001, ex * ex + ez * ez), 0.0, 1.0)
				var dx: float = nx - q[0] - ex * t
				var dz: float = nz - q[1] - ez * t
				var r: float = q[4] + r0
				var d2 := dx * dx + dz * dz
				if d2 < r * r:
					if q[5] - p.y < Tops.STEP + 0.01 and Build.built(q[0] + ex * t, q[1] + ez * t, p.y) > q[5]: continue      # the side of a footing whose top he steps up on
					if Treads.leads_over(p, q[0] + ex * t, q[1] + ez * t, q[5]): continue
					var d := maxf(0.01, sqrt(d2))
					nx = q[0] + ex * t + dx / d * r
					nz = q[1] + ez * t + dz / d * r
					hit = true
			var by := Tops.aside(nx, nz, p.y, up, Vector2(p.x, p.z))
			jam = maxf(jam, Tops.jam)
			if by.x != nx or by.y != nz: hit = true
			nx = by.x
			nz = by.y
			if not hit: break
		for q in walls:
			if q[5] - p.y < 1.2 or p.y + 1.7 < q[6] or q.size() > 8 or roof or not Things.through(p.x, p.z, nx, nz, q): continue      # over what is low he comes in a leap, and on its middle he is helped over
			nx = p.x
			nz = p.z
			break
		var run := Vector2(nx - p.x, nz - p.z).length()
		if ground and not dry and run > 1e-5 and not (swim and Land.height(nx, nz) < p.y):   # too steep to walk up: along it (what lies under a swimmer does not stop him)
			var h0 := Land.height(p.x, p.z)
			if _too_steep(nx, nz, h0, run):
				var q := Land.normal(nx, nz)
				var m := maxf(0.001, Vector2(q.x, q.z).length())
				var out := ((nx - p.x) * q.x + (nz - p.z) * q.z) / m
				nx -= q.x / m * out
				nz -= q.z / m * out
				if _too_steep(nx, nz, h0, run):
					nx = p.x
					nz = p.z
		var on := maxf(p.y, _or(Build.footing(p.x, p.z, p.y), -1e9))
		var bar := Build.bars(p.x, p.z, on)
		if bar == null:      # (what is built over him where he stands does not hold him fast)
			bar = _barred(nx, nz, on)
			if bar:      # along it, one way or the other
				var go := Vector3(nx - p.x, 0, nz - p.z)
				nx = p.x
				nz = p.z
				for way: Vector3 in [bar.X.basis.x, bar.X.basis.z]:
					var s := way.normalized() * go.dot(way.normalized())
					if s.length() > 1e-5 and _barred(p.x + s.x, p.z + s.z, on) == null:
						nx += s.x
						nz += s.z
						break
		if Ship.deck_of:      # on his ship's deck her sides hold him in, however far out she lies
			var q := Ship.held_in(nx, nz, p.y)
			nx = q.x
			nz = q.y
		elif Land.coast(nx, nz) < -11.0 and not Frost.far(nx, nz) and not Ship.by(nx, nz) and not Floes.holds(nx, nz, p.y):          # no further out than a swimmer goes, but about his own ship
			var q := Frost.homeward(Vector2(p.x, p.z), Vector2(nx, nz), dt / n)
			nx = q.x
			nz = q.y
		p.x = nx
		p.z = nz

## What he has built that is in his way there, a little before his chest meets it.
func _barred(nx: float, nz: float, y: float) -> Build.Piece:
	var way := Vector2(nx - p.x, nz - p.z).normalized() * 0.2
	var q := Build.bars(nx + way.x, nz + way.y, y)
	if q != null and Treads.knows(q.k) and q.X.basis.z.dot(Vector3(way.x, 0, way.y)) < -0.1 and Build.bars(nx, nz, y) == null and (q.inv * Vector3(p.x, p.y, p.z)).z > q.K.dz0 - 0.4: return null      # he comes to its foot: that hangs a little over the ground, and he steps up on it
	return q

## What stops him is a slope over his whole next pace; a ledge or a hump within it he steps up on (Robin, 2026-12-28: "The hero has troubles walking up/down hill
## sometimes": it was asked of every hand's breadth, and one uneven bit stopped him dead; tests/hills.gd).
const STEEP := 1.45
const PACE := 0.8
func _too_steep(nx: float, nz: float, h0: float, run: float) -> bool:
	var up := Land.height(nx, nz) - h0
	if up <= run * 1.25: return false
	if up > 0.45: return true
	var k := PACE / maxf(1e-5, Vector2(nx - p.x, nz - p.z).length())
	return Land.height(p.x + (nx - p.x) * k, p.z + (nz - p.z) * k) - h0 > STEEP * PACE

## On the ground, in the water or in the air.
func _stand(dt: float, far: float) -> void:
	var g := Land.height(p.x, p.z)
	deck = maxf(maxf(_or(Build.footing(p.x, p.z, p.y), -1e9), Ship.deck(p.x, p.z, p.y)), Frost.top(p.x, p.z, p.y))
	var top := maxf(Tops.floor_at(p.x, p.z, p.y, Tops.STEP if ground or v.y > 0.0 else Tops.HOP), jam)
	on = Tops.under if top > maxf(deck, g) else null
	deck = maxf(deck, top)
	var fl := maxf(deck, g + _boards(p.x, p.z))
	slide = Vector2.ZERO
	if ground and on and p.y < top + 0.3 and not (on.node and Vector2(v.x, v.z).length() > 0.4):       # too steep to stand on: down it (over a boat's side he may go, but not stay on it)
		var down := Tops.slip(on, p.x, p.z, top)
		if down != Vector2.ZERO: slide = down.normalized() * (SLIDES if on.node == null else 1.1)
	if v.y > 0.0 and p.y + 1.82 > minf(_or(Build.ceiling(p.x, p.z, p.y), 1e9), Tops.ceiling(p.x, p.z, p.y)): v.y = 0.0
	var lv := Sea.over(p.x, p.z, g)
	var rest := lv - 1.18
	var deep := lv - g > (0.90 if swim else 1.22) and not deck > lv - 1.1 and (swim or not Ship.on_deck())      # (no swell reaches him in her hold)
	var was := swim
	if deep and (was and ground or p.y <= rest + 0.06 and (v.y <= 0.0 or ground)):   # the water carries him: he goes under by the speed he came with, and rides the swell
		if not was:
			if v.y < -2.4:
				Bits.splash(p.x, p.z, minf(1.6, -v.y / 5.0))
				Snd.say("splash", minf(1.0, -v.y / 7.0))
			jumped = false
		v.y += ((rest - p.y) * 44.0 - v.y * 7.5) * dt
		p.y = maxf(g, p.y + v.y * dt)
		ground = true
		swim = true
		return
	swim = false
	if was and not deep: v.y = 0.0
	if ground and not deep:
		if p.y - fl > 0.55 + far * 1.2:
			ground = false
			still = false
			air = 0.0
			_arc = 0.5
			v.y = 0.0
		else: p.y = fl
	if ground and not deep: return
	ground = false
	v.y -= MOVE.g * dt
	p.y += v.y * dt
	air += dt
	if p.y > fl or v.y > 0.0: return
	var hard := -v.y
	p.y = fl
	land = minf(1.0, hard / 11.0)
	v.y = 0.0
	ground = true
	if jumped and leapt > 0.3:       # he runs on from the foot he reached out with
		gait = 0.57 if lead > 0.0 else 0.07
		going = true
	jumped = false
	if lv - g > 0.12 and not deck > lv:
		Bits.splash(p.x, p.z, minf(1.0, hard / 9.0))
		Snd.say("splash", minf(0.8, hard / 10.0))
	elif hard > 4.5:
		if not deck > g + 0.05: Bits.burst("dust", p + Vector3(0, 0.04, 0), 5, 0.5)
		Snd.say("land", minf(1.0, hard / 9.0))

## His feet leave their marks; a swimmer leaves rings.
func _steps(dt: float, sp: float) -> void:
	if swim:
		_paces += dt
		if sp > 0.0 and _paces > 0.62:
			_paces = 0.0
			_side = -_side
			if _side > 0.0: Snd.say("swim", 0.7)
			Bits.it.ring(p.x + sin(yaw) * 0.5, p.z + cos(yaw) * 0.5, 0.7, 0.6, 1.2)
		return
	if not ground or not dash.is_empty(): return
	var q := Vector2(v.x, v.z).length()
	_paces += q * dt
	if _paces < (1.75 if q > 7.0 else 1.5 if q > 5.0 else 1.15 if q > 2.6 else 0.72): return
	_paces = 0.0
	_side = -_side
	var g := Land.height(p.x, p.z)
	var up := deck > g + 0.05
	if not up: Bits.it.step(p.x, p.z, yaw + off + leg, _side, q)
	if not aloud: return
	var soft := 0.35 if Main.it.hands.sneak_on else 0.9
	Snd.step(Ears.ground(self, up), soft)
	if Garb.clinks() > 1.0: Snd.say("arms.mail", soft * 0.8, randf_range(0.94, 1.06))

# ---------------------------------------------------------------- how it looks

func _show(dt: float, I: Hands, face: bool, back: bool, fwd: float, side: float, sp: float, was: Vector3, meant: Vector3) -> void:
	# his feet at once, his body turned toward the way he goes
	var o := 0.0
	var l := 0.0
	var rev := back
	var moves := fwd != 0.0 or side != 0.0
	if face and moves:
		var a := -atan2(side, fwd)
		if I.aim:      # from the hips up the archer stays as he stands, side on to his mark (Robin, 2026-12-29: "it should have the same animation as standing still, just leaning slightly"); his legs go every way from there
			var on := SIDE_ON if stance is Body.Pose and stance.by_q else PI / 4.0      # (behind a crossbow half on)
			l = wrapf(a + on, -PI, PI)
			rev = absf(l) > PI / 2.0
			if rev: l = wrapf(l + PI, -PI, PI)
			o = -on
		else:
			if at != null and sp > 0.0: a = angle_difference(yaw, atan2(meant.x, meant.z))    # he faces his foe, not where the player looks
			rev = absf(a) > 1.6
			if rev: a = wrapf(a + PI, -PI, PI)
			o = clampf(a, -PI / 4.0, PI / 4.0)
			l = a - o
	var bent: bool = I.aim and stance is Body.Pose and stance.by_q and not swim      # his bow is up
	if bent and not ground and not moves: o = -SIDE_ON      # (in the air his hips are side on too)
	if ground or not jumped or bent:
		off = toward(off, o, 11.0, dt)
		leg = toward(leg, l, 11.0, dt)
	var archer := bent and ground
	_sidles = toward(_sidles, 1.0 if archer and moves and sp > 0.0 else 0.0, 9.0, dt)
	_tips = _tips.lerp(Vector3(-side, 0, fwd).normalized() * TIPS if archer and moves and sp > 0.0 else Vector3.ZERO, 1.0 - exp(-7.0 * dt))
	drawn = toward(drawn, p.y, 9.0 if rung else 28.0, dt) if ground and not swim else p.y
	drawn = clampf(drawn, p.y - 0.35, p.y + 0.35)
	land = toward(land, 0.0, 9.0, dt)
	sink = toward(sink, (0.17 if sp > 0.0 else 0.27) if swim else 0.0, 6.0, dt)
	tilt = toward(tilt, (1.34 if sp > 0.0 else 0.10) if swim else 0.0, 6.0, dt)
	lean = toward(lean, clampf(turned * -0.035, -0.20, 0.20) if sp > RUNS and ground and not face else 0.0, 7.0, dt)
	var hopping: bool = not dash.is_empty() and dash.hop
	var a := yaw + off
	var y := drawn - land * 0.05 + tilt * 0.77 - sink
	if hopping: y += sin(PI * minf(1.0, dash.t / DASH_T)) * 0.15
	var turn := Vector3(tilt, a, lean)
	if down:           # fallen: he comes to lie along the ground, whichever way it slopes
		var sx := sin(a)
		var sz := cos(a)
		var u := minf(1.0, one.get("t", 9.0))
		var e := u * u * (3.0 - 2.0 * u)
		var hd := _under(p.x - sx * 1.35, p.z - sz * 1.35)
		var ft := _under(p.x + sx * 0.35, p.z + sz * 0.35)
		var lf := _under(p.x - sx * 0.5 + sz * 0.3, p.z - sz * 0.5 - sx * 0.3)
		var rt := _under(p.x - sx * 0.5 - sz * 0.3, p.z - sz * 0.5 + sx * 0.3)
		turn = Vector3(clampf(atan2(hd - ft, 1.7), -0.5, 0.5) * e, a, clampf(atan2(lf - rt, 0.6), -0.5, 0.5) * e)
		y += clampf(ft + (hd - ft) * 0.35 / 1.7 - p.y - 0.05, -0.5, 0.5) * e
	if Rime.on and ground: y -= Rime.DEEP * Rime.sunk
	fig.position = Vector3(p.x - sin(a) * tilt * 0.7, y, p.z - cos(a) * tilt * 0.7)
	fig.rotation = turn
	position = p
	# what his legs do is what he means to do, not what shoves him; and where a wall holds him he stands
	if dt > 0.004: got = toward(got, Vector2(p.x - was.x, p.z - was.z).length() / dt, 14.0, dt)
	if sp <= 0.2: stuck = 0.0
	elif ground and not swim and dash.is_empty(): stuck = stuck + dt if got < sp * 0.25 else 0.0
	speed = 0.0 if stuck > 0.12 else Vector2(v.x, v.z).length() if not ground or swim or not dash.is_empty() else sp if sp > 0.2 else 0.0
	var way := -1.0 if rev else 1.0
	var r := 1.0
	var k := 13.0
	clip = "idle"
	if swim:
		clip = "swim" if sp > 0.0 else "tread"
		r = 1.05 if sp > 0.0 else 0.8
	elif not ground and (jumped or air > 0.12):
		clip = "leap"
		k = 18.0
	elif speed > 0.2:
		if I.sneak_on or stoops:
			clip = "sneak_walk"
			r = speed / 1.43 * way
		elif speed < 2.6:
			clip = "walk"
			r = speed / 1.43 * way * (1.25 if rev or archer else 1.0)
		elif speed < RUNS:
			clip = "jog"
			r = 24.0 / 30.0 * speed / 2.55 * way
		else:
			clip = "run"
			r = 22.0 / 30.0 * speed / 3.77 * way
	elif I.sneak_on or stoops:
		clip = "sneak"
	stands = speed <= 0.2 and not swim and ground
	fast = speed > SPRINTS and not face
	backing = rev and clip == "walk"
	var bow := 0.0
	if swim or not ground or down: pass
	elif I.sneak_on or stoops: bow = (0.62 if stoops else 0.40) - (0.0 if speed > 0.2 else 0.012 * sin(body.t * 2.1))
	elif not dash.is_empty(): bow = 0.28 if dash.hop else 0.0
	elif is_("root"): pass
	elif speed > SPRINTS and not face: bow = 0.26
	elif hauls(): bow = 0.12
	elif speed > RUNS and not face: bow = 0.06
	_bend = bow
	_clips(dt, r, k, sp > 0.2, I)
	trail.visible = swim
	if swim:
		trail.global_position = Vector3(p.x, 0.05, p.z)
		trail.rotation.y = a
		_go_w = toward(_go_w, 1.0 if sp > 0.0 else 0.0, 3.0, dt)
	_on_w = toward(_on_w, 1.0 if swim else 0.0, 4.0, dt)
	if swim: (trail.material_override as ShaderMaterial).set_shader_parameter("state", Vector2(_go_w, _on_w))
	_light(dt)

var _go_w := 0.0
var _on_w := 0.0

## What his legs do and what his arms do: an act over all, else what he holds himself at, else as the legs go; then his body over the movements (src/body.gd).
func _clips(dt: float, r: float, k: float, moving: bool, I: Hands) -> void:
	var lo := clip
	var up := clip
	var rl := r
	var ru := r
	var kl := k
	var ku := k
	var hopping: bool = not dash.is_empty() and dash.hop
	var h := hold
	var F: bool = fixed != null
	if not dash.is_empty():
		_dashed = 0.0
		_hopped = hopping
	else: _dashed += dt
	if _dashed < 0.10:       # he comes out of a dash as he went in, not in one frame
		kl = 4.0 + _dashed * 110.0
		ku = kl
	if not dash.is_empty() and one.is_empty():
		lo = "sneak" if hopping else "dodge"
		up = lo
		kl = 10.0 + minf(20.0, dash.t * 260.0)
		ku = kl
	if not h.is_empty():
		up = h.name
		ru = h.get("rate", 1.0)
		ku = h.get("k", 14.0)
		if h.get("full") and not moving:
			lo = up
			rl = ru
			kl = ku
	# at rest he looks about him now and then
	var rest := clip == "idle" and stands and one.is_empty() and h.is_empty() and stance == null and dash.is_empty() and not F
	if rest and mate != null: _idle = maxf(_idle, 4.0)
	elif rest:
		_idle -= dt
		if _idle < 0.0:
			lo = "idle_look"
			up = lo
			rl = 1.0
			ru = 1.0
			kl = 5.0
			ku = 5.0
			if _idle < -6.2: _idle = 8.0 + randf() * 7.0
	else: _idle = maxf(_idle, 5.0)
	var o := one
	var acts := not o.is_empty()
	var tracked: bool = acts and o.get("track") != null
	if acts:
		var hurt := is_("hurt")
		o.t += maxf(dt, real) if hurt and o.t < 0.05 else dt
		var u := minf(1.0, o.t / o.dur)
		var e := u
		if o.get("bite") and u > o.hit:      # the blade stays in what it struck a moment, and is drawn back
			var c := smoothstep(0.30, 1.0, (u - o.hit) / (1.0 - o.hit))
			e = o.hit * (1.0 - 0.42 * c) if tracked else o.at - 0.17 * c
		elif o.has("ease"): e = o.ease.call(u)
		if not o.get("did") and u >= o.hit:
			o.did = true
			if o.get("on"): o.on.call()
		if not tracked:
			up = o.get("up", o.name)
			if o.has("up"): ru = 1.0
			ku = o.k
			if o.get("full", true) and not moving and ground and not swim or o.get("root"):
				lo = o.name
				kl = o.k
		o.q = o.from + (o.to - o.from) * e
		if u >= 1.0 and not o.get("stay"):
			if is_same(one, o): one = {}
			if o.get("done"): o.done.call()
	var L := fig.low
	var U := fig.up
	# one clock for the steps of walk, jog and run, so that one passes into the other on the same foot; from a stand it begins with a push
	var gc := GO.has(lo)
	var foot: float = body.steps.sense(dt, self, lo, rl) if body.steps else NAN      # he has just set off, stopped or turned about
	if body.steps:
		kl = body.steps.sooner(kl)
		if up == lo: ku = kl
	if gc:
		if not going: gait = 0.45 if r < 0.0 else gait if not dash.is_empty() else 0.30
		if not is_nan(foot): gait = foot
		gait = fposmod(gait + rl * dt / fig.span(lo), 1.0)
		going = true
	elif dash.is_empty(): going = false
	L.mix(lo, rl, dt, kl)
	U.mix(up, ru, dt, ku)
	for n: String in GO:
		var q := fposmod(gait + GO[n], 1.0)
		L.act(n).set_part(q)
		U.act(n).set_part(q)
	if acts and not tracked:
		if not o.has("up"): U.act(o.name).set_part(o.q)
		if lo == o.name: L.act(o.name).set_part(o.q)
	elif not acts and h.has("at") and h.at != null:
		U.act(h.name).set_part(h.at)
		if lo == h.name: L.act(h.name).set_part(h.at)
	if not dash.is_empty() and not acts and not hopping:
		var q: float = dash.t / DASH_T * 0.56
		L.act("dodge").set_part(q)
		U.act("dodge").set_part(q)
		if dash.t > 0.17: gait = 0.80
	if lo == "leap":
		var q := 0.98 * (minf(1.0, air / 0.8) if jumped else 0.6)
		L.act("leap").set_part(q)
		if up == "leap": U.act("leap").set_part(q)
	elif lo == up and not gc and not (acts and not tracked) and not h.has("at") and dash.is_empty(): U.act(up).t = L.act(lo).t
	L.advance(dt)
	U.advance(dt)
	fig.sample()
	if body.steps: body.steps.over(dt, fig)
	_hush = toward(_hush, 1.0 if _under_it and gc and up == lo and not tracked else 0.0, 11.0, dt)
	if _hush > 0.01: Man.quiet(fig, 0.42 * _hush)      # his elbows would go through the shield on his back: only as his arms swing with his steps, never while they do something else (until 2026-12-30 he let the drawn bow sink a foot as he went)
	_pose(dt, o, acts, tracked, hopping, rest, F, I, lo, up)
	body.tick(dt)
	fig.write()
	Crossbow.step(self, dt)
	sling.hang(sling.shield, "arm", "shieldLow" if in_hand.has("shieldLow") else "shieldBack", Sling.ROUND.shield)
	sling.hang(sling.quiver, "back", "quiverHip", Sling.ROUND.quiver)
	fig.pale(real)
	if not (hides or Garb.PIECE.get(wear.get("hood"), {}).has("helm")): hang.swing_hair(dt)
	if wear.get("cloak"): hang.swing_cape(dt, swim, _under if down or F and fixed.get("lie") else Callable())
	_face(dt)

## How far on its way his leap is: up by his own speed, down by how soon he will meet what lies under him there, a ledge or a slope.
func _aloft(dt: float) -> float:
	if v.y > 0.0: _arc = maxf(_arc, 0.5 - 0.5 * minf(1.0, v.y / float(MOVE.jump)))
	else:
		var x := p.x + v.x * 0.2
		var z := p.z + v.z * 0.2
		var under := maxf(Land.height(x, z), _or(Build.footing(x, z, p.y), -1e9))
		under = maxf(under, Sea.over(x, z, under) - 1.18)
		var deep := maxf(0.0, p.y - under)
		var soon := (v.y + sqrt(v.y * v.y + 2.0 * float(MOVE.g) * deep)) / float(MOVE.g)
		_arc = maxf(_arc, minf(1.0, maxf(0.5, 1.0 - 0.5 * soon / 0.40)))
	return _arc

## The pose laid over the movements, and all else that is asked of the body this frame.
func _pose(dt: float, o: Dictionary, acts: bool, tracked: bool, hopping: bool, rest: bool, F: bool, I: Hands, lo: String, up: String) -> void:
	var B := body
	_stow(dt, o)
	var gone: bool = o.has("throws") and o.q > o.hit and o.q < 0.86      # he has thrown it: the next one he takes from his belt
	if gone != _empty:
		_empty = gone
		if fig.grip.get("R"): fig.grip.R.visible = not gone
		fists()
	var blow: bool = acts and o.get("blow")
	var hurt: bool = acts and o.get("hurt")
	var on_haft: bool = o.get("kind") == "spear" or stance is Body.Pose and (stance.haft != 0.0 or stance.track != null and stance.track.two) or reach.L is Dictionary and reach.L.has("haft")
	var two: bool = in_hand.has("R") and not in_hand.has("L") and not bears() and not sling.busy() and (o.track.two if tracked else on_haft)
	if two != _both:
		_both = two
		fists()
		B.left.known = false
	var P: Body.Pose = null
	var key: Variant = null
	var aloft := not ground and not swim and not F and not down and (jumped or air > 0.12)
	var by_kh := -1.0
	if tracked:
		var since: float = o.t - o.get("began", 0.0)      # a cut that follows no other begins in the middle of its movement (Fight.swing), and is gone into as softly
		var q := pow(since / 0.07, 2.0) * 160.0
		var sl := minf(1.0, 0.40 + since / 0.03 * 0.60) if blow else 1.0
		P = _shown
		P.track = o.track
		P.u = o.q
		P.k = 42.0 + q
		P.kh = (50.0 + q) * sl
		P.kin = o.get("kin", 48.0) * sl
		P.cap = blow and o.q < o.hit * 0.6
		P.body = o.get("body", 1.0)
		P.chest = o.get("chest", 1.0)
		P.head = 1.0 if o.track.has_hd else -1.0
		P.free = o.has("kick") or o.has("leap") and (not ground or o.q < 0.72)      # running too he gets his leg up; and in the air there is no ground to run on
		P.sway = false
		key = o
	elif hopping and not acts:
		var d := Vector3(dash.x, 0, dash.z).rotated(Vector3.UP, -yaw)
		P = _free_pose(Strokes.hop(dash.t / DASH_T, d.x, d.z), 60.0, 60.0)
		key = "free"
	elif aloft and not acts and not (stance != null and stance.by_q):      # (with the bow drawn only his legs leap)
		P = _free_pose(Strokes.leap(_aloft(dt), leapt, lead, clampf((-v.y - 10.0) / 4.0, 0.0, 1.0), air), 34.0, 26.0)
		var free: bool = stance == null and hold.is_empty() and not heavy
		P.chest = 1.0 if free else 0.0
		P.kh = 26.0
		# what lies easy in his hand goes with the arm; a spear, a torch, a shield stay as they are carried
		P.has_r = free and (reach.R == null or is_same(reach.R, Stance.LOW) or is_same(reach.R, Stance.HIGH))
		P.has_l = free and reach.L == null and not in_hand.has("L")
		key = "free"
	elif rung and climbs and not acts:
		P = _free_pose(Strokes.climb(sin(p.y / 0.60 * TAU), F and fixed.has("rope")) if not Perch.busy() else Perch.pose(), 30.0, 18.0 if not Perch.busy() else 34.0)
		P.has_r = true
		P.has_l = true
		P.kh = 40.0
		key = "free"
	elif acts and not blow and o.name != "bow_shoot": P = null
	elif stance != null: P = Strokes.without(stance, "L") if stance == Strokes.POSE.fists and in_hand.get("L") == "torch" else stance   # a burning torch is no fist before his face
	elif stoops and stands and not F: P = Strokes.POSE.stoop
	elif I.sneak_on and stands and not F: P = Strokes.POSE.crouch
	elif land > 0.12 and stands and not F and not acts:
		P = _free_pose(Strokes.POSE.crouch.v, 20.0, 20.0 * land + 6.0)
		P.free = false
		P.body = minf(0.8, land * 1.4)
		P.chest = minf(0.6, land)
		P.head = 0.0
		key = "land"
	if key == null and P != null: key = P
	B.clear()
	B.take(P)
	# a stance taken up is reached for, not put on: slower out of a stroke
	if not is_same(key, _key0) and not (key is String and _key0 is String and key == _key0):
		_fresh = 0.0
		_hot = _key0 is Dictionary
		_key0 = key
	else: _fresh += dt
	if P != null and not tracked and _fresh < (0.10 if _hot else 0.034):
		B.kh = minf(B.kh, 28.0 if _hot else 45.0)
		B.kin = minf(B.kin, 26.0 if _hot else 32.0)
		B.cap = true
	_glance = toward(_glance, 1.0 if rest and _idle < 0.0 else 0.0, 5.0, dt)
	var spread := 0.0
	if hurt and tracked: spread = 1.1 * (1.0 - o.t / o.dur)
	_wing = toward(_wing, spread, 40.0 if hurt else 14.0, maxf(dt, real) if hurt else dt)
	_bow = toward(_bow, 0.0 if F or P != null and P.chest != 0.0 else _bend, 10.0, dt)
	_long = toward(_long, 1.19 if fast else 0.8 if (backing or _sidles > 0.5) and speed > 0.2 else 1.0, 6.0 if fast else 9.0, dt)
	B.real = real
	B.yaw = yaw
	B.off = off
	B.leg = 0.0 if F else leg
	B.stand = stands and not F and not down and dash.is_empty() and not rung and not (acts and not tracked and o.get("root")) and not ((I.sneak_on or stoops) and P == null) and clip != "carry"
	B.rigid2 = not dash.is_empty() and not hopping
	if F: B.feet = fixed.get("feet", Vector3.ZERO)
	B.rigid = F or down or swim or tilt > 0.05
	if swim: B.nod = -0.62 if speed > 0.2 else -0.16
	if heavy: B.dy = -0.07
	elif ground and not stands: B.dy = -0.11 * land      # his knees take it as he runs on
	B.stride = _long
	if lo in ["walk", "jog", "run", "sneak_walk"] and not (F or down or swim or rung) and dash.is_empty() and ground:
		B.step = "sprint" if fast else lo
		B.step_u = fig.low.act(lo).t / fig.span(lo)
	B.step_up = up in ["walk", "jog", "run", "sneak_walk"]
	B.alive = 0.0 if I.aim or P != null and P.by_q else 0.5 if heavy or stoops else 1.0
	B.arms = 1.0 - 0.42 * _hush
	B.felt = dash.is_empty() and shove == null and step == null and not F and not down
	if _sidles > 0.002:
		B.toes = lerpf(1.0, 0.45, _sidles)
		B.apart = 0.085 * _sidles
		B.level = 0.9 * _sidles
	if _tips.length() > 0.001: B.tip = _tips
	# the archer's hips are as high as he stands, whatever his legs do, and stay where he is: the bow keeps its place; sneaking he is as low when he stands as when he goes
	_bides = toward(_bides, 1.0 if P != null and P.by_q and ground and not swim and not F else 0.0, 9.0, dt)
	_crept = toward(_crept, 0.30 if stoops else CREPT if I.sneak_on else 0.0, 9.0, dt)
	if _bides > 0.004:
		B.bides = 0.8 * _bides
		B.sits = _bides
		B.sits_at = bow_high - _crept
	var knees := 0.24 if stoops and P != null and P.track == null and not is_same(P, Strokes.POSE.stoop) or stoops and tracked else 0.0
	if P != null and P.by_q: knees = 0.0      # (an archer's hips are told below)
	_ducks = toward(_ducks, knees, 11.0, dt)
	B.kneels = _ducks
	if _ducks > 0.002: B.dy -= _ducks      # a blow and a guard are made standing; under the cave's low roofs he makes them from his knees
	B.glance = _glance
	B.wing = _wing
	if stands and P != null and (P.sway or P.by_q): B.poise = 1.0
	if (not dash.is_empty() or _dashed < 0.4) and not _hopped: B.least = 0.56
	B.numb = hurt and o.t < 0.05
	B.calm = rest
	B.still = stands
	B.quick = 1.0 if blow else 0.0
	B.lean = _bow * (0.4 if P != null else 1.0) + (0.16 if heavy else 0.0)
	_tipped = toward(_tipped, 8.0 if fast else 0.0, 8.0, dt)      # (until 2026-12-29 all of it in one picture, as he began to sprint and as he stopped)
	B.pelvis = _tipped if _tipped > 0.02 else 0.0
	B.twist = twist
	B.pitch = pitch
	B.look = fixed.get("look") if F else null if down or swim else look if look != null else mate
	B.out = 4.0 + _dashed * 80.0 if _hopped and _dashed < 0.10 else 14.0 if acts else 10.0
	B.puff = 1.8 if fast else 1.0
	B.gait = gait
	B.one_hand = not bears()
	B.empty_l = B.one_hand and not in_hand.has("L") and reach.L == null and not sling.busy() and not F
	if (heavy or one.has("grab")) and not F: _by_the_legs()
	B.reach_r = reach.R if reach.R != null else {}
	B.reach_l = reach.L if reach.L != null else {}
	if bears() and not (F or down or swim): B.laden = 0.55 if alert or guarding else 1.15 if fast else 1.0
	_up = _up + dt if guarding and in_hand.has("arm") else 0.0
	if _up > 0.0 and is_same(P, Strokes.POSE.wall):
		B.snap = _up
		if _up >= Body.LOCK and _up - dt < Body.LOCK: Snd.say("shieldup", 1.0, randf_range(0.96, 1.05))      # it locks
		if _up > Body.LOCK and _up < Body.LOCK + Body.RINGS and not F: B.dy -= 0.022 * sin((_up - Body.LOCK) / Body.RINGS * PI)      # his knees feel it
	if sling.busy() and not guarding and not in_hand.has("L"):      # his hand goes up over the shoulder with it, or up to fetch it
		B.busy_l = true
		B.reach_l = Stance.over_shoulder(sling.shield.u, sling.shield.way)
	if not (F or swim or down or rung):
		B.earth = _under
		if not (aloft or hopping or tilt > 0.05): B.floor_at = _under

## A beast over his shoulders is held by its shanks (src/borne.gd says where they are).
func _by_the_legs() -> void:
	if RaidLoot.held() != null:      # a chest in his arms (src/raid_loot.gd)
		reach.merge(RaidLoot.hands(), true)
		return
	var l := Fight.loads()
	l.reverse()
	for b: Foe in l: if b.fig and b.fig.fall and b.fig.fall.on_him: reach.merge(b.fig.fall.on_him.hands(), true)
	var g: Variant = one.get("grab")      # the one he bends for, or lays down
	if not is_instance_valid(g) or g.fig == null or g in l: return
	if g.fig.fall and g.fig.fall.on_him: reach.merge(g.fig.fall.on_him.hands(), true)
	elif not g.held:
		var to := Borne.grab(g, self)
		if l: to.erase("L")      # his left has the first by the legs
		reach.merge(to, true)

func _free_pose(v_: PackedVector4Array, k: float, kin: float) -> Body.Pose:
	var P := _shown
	P.track = null
	P.v = v_
	P.k = k
	P.kin = kin
	P.kh = 60.0
	P.has_r = false
	P.has_l = false
	P.free = true
	P.body = 1.0
	P.chest = 1.0
	P.head = -1.0
	P.cap = false
	P.sway = false
	return P

## Sitting, lying or rowing: he is where he is put, and only his body moves.
func _fixed(dt: float) -> void:
	var F: Dictionary = fixed
	var I: Hands = Main.it.hands
	if not F.has("rope"): I.jump = false      # on a rope it lets go (Hook)
	want_dash = false
	v = Vector3.ZERO
	speed = 0.0
	p = Vector3(F.x, F.y, F.z)
	drawn = p.y
	yaw = F.yaw
	off = 0.0
	leg = 0.0
	ground = true
	swim = false
	stands = true
	dash = {}
	position = p
	fig.position = p
	fig.rotation = Vector3(F.get("tilt", 0.0), yaw, F.get("roll", 0.0))
	trail.visible = false
	if F.get("arms"):      # he stands on a boat's boards with the bow: his arms are his own
		clip = F.clip
		_clips(dt, 1.0, F.get("k", 9.0), false, I)
		_light(dt)
		return
	one = {}
	stance = null
	hold = {"name": F.clip, "rate": F.get("rate", 1.0), "full": true, "k": F.get("k", 9.0)}
	if F.has("at"): hold.at = F.at
	if F.get("lie"):
		reach = LIE.duplicate()
		Bedclothes.over(fig, F, dt, F.get("made", false))
		for l in [sling.shield, sling.quiver]: fig.cover.lays_by(l.node)
	clip = F.clip
	_clips(dt, hold.rate, hold.k, false, I)
	_light(dt)

# ---------------------------------------------------------------- his face, the torch, the water

## He blinks, his brows go down in a fight, his teeth show in a heavy blow and when he is hurt.
func _face(dt: float) -> void:
	var hurt: bool = not one.is_empty() and (one.name == "hit" or one.get("hurt", false))
	var hard: bool = is_("blow") and (is_("end") or is_("heavy"))
	var shut: bool = fixed != null and fixed.get("lie", false) or down and one.get("t", 9.0) > 0.9
	_wink -= dt
	if _wink < -0.16: _wink = 2.4 + randf() * 3.6
	_lids = toward(_lids, 1.0, 8.0, dt) if shut else sin(PI * minf(1.0, -_wink / 0.16)) if _wink < 0.0 else 0.6 if hurt else 0.0
	_brow = toward(_brow, 0.0 if shut else 1.0 if hurt else 0.9 if stance != null or is_("blow") or alert else 0.3 if fast else 0.0, 9.0, dt)
	_grit = toward(_grit, 1.0 if not shut and (hurt or hard) else 0.0, 16.0, dt)
	var m: MeshInstance3D = fig.parts.face
	m.set_blend_shape_value(0, _lids)
	m.set_blend_shape_value(1, _brow)
	m.set_blend_shape_value(2, _grit)
	var t: Variant = one.get("track")
	var T := Strokes.TRACK
	var k := "fist" if rung and climbs or heavy and RaidLoot.held() == null else "open" if heavy or swim or t != null and (t == T.pick or t == T.eat or t == T.eatL) else "loose"
	grasp("R", k)
	grasp("L", k)

## The torch burns in the hand that has it, and lights what is round him.
func _light(dt := 0.0) -> void:
	if flame == null and torch_on and ResourceLoader.exists("res://src/flame.gd"):
		flame = load("res://src/flame.gd").make(0.42)
		flame.top_level = true
		add_child(flame)
	if flame: flame.visible = torch_on
	if not torch_on:
		lamp.light_energy = BeltLamp.SHINES * _glare() if BeltLamp.tick(self, dt) else 0.0
		return
	var g: Node3D = fig.place("L" if in_hand.get("L") == "torch" else "R")
	var a := g.global_transform * Vector3(0, 0.40, 0)
	if flame: flame.global_position = a
	lamp.global_position = a + Vector3(0, 0.35, 0)
	lamp.light_energy = _glare()

func _glare() -> float:
	return (0.5 + (6.0 * lerpf(0.95, 0.40, Main.it.view.bent) if Cave.inside() else 5.2 * float(Main.it.sky.now.get("night", 1.0)))) * (0.9 + 0.1 * sin(body.t * 13.0) * sin(body.t * 7.3))

## Rings about a swimmer, and a wake behind him when he goes.
func _wake() -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var g := PlaneMesh.new()
	g.size = Vector2(7, 9)
	g.subdivide_width = 14
	g.subdivide_depth = 18
	g.center_offset = Vector3(0, 0, -2.6)
	m.mesh = g
	var s := ShaderMaterial.new()
	s.shader = load("res://shaders/wake.gdshader")
	s.render_priority = 1
	m.material_override = s
	m.top_level = true
	m.visible = false
	m.extra_cull_margin = 2.0
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m

class_name Smithy
extends RefCounted
## His smithy (chapter 2): charcoal burnt in a clamp, ore smelted in the furnace, and what is forged at the anvil, with the hearth beside it that keeps the iron hot. Arnor tells him how
## (`talk:arnor:copper`); from then on he may build all four. The recipes are Goods.RECIPES, the time and the sounds Crafting's.
## What makes the work go quicker, nothing that is demanded: a roof over it, and a smith at hand (mine; "reward, don't punish").

const KIND := {"clamp": "charClamp", "furnace": "furnace", "anvil": "anvil"}
const WORK := {"charClamp": "Burn charcoal", "furnace": "Smelt", "anvil": "Work at the anvil"}      ## what the prompt says there, as at the bench and the loom (Wayne, QA: it said nothing, and E did nothing)
const REACH := 2.9
const HEARTH := 6.0           ## the anvil wants a hearth so near
const ROOFED := 0.75
const HELPED := 0.6
const SPARE := 4              ## with a smith at hand one bar of so many is saved

static func may() -> bool: return Play.S.did.has("talk:arnor:copper") or Play.S.held.has("ironBar")

## The clamp, the furnace or the anvil he stands at, or null. An anvil with no hearth near is a block of iron.
static func by(at: String) -> Variant:
	var q: Variant = Play.near(Play.pieces(KIND[at]), REACH)
	return q if at != "anvil" or q == null or hearth(q) != null else null

static func hearth(of: Variant) -> Variant:
	for h: Variant in Play.pieces("smithHearth"): if Vector2(h.x - of.x, h.z - of.z).length() < HEARTH: return h
	return null

## A smith who lives where he lives stands by him.
static func helped() -> bool:
	var A: Variant = Main.it.smith if Main.it else null
	return A != null and A.get("at") in ["home", "forge"] and Vector2(A.x - Main.it.hero.p.x, A.z - Main.it.hero.p.z).length() < 40.0

## Where Arnor stands of a day once there is copper (Robin, 2026-10-26: he "brings in the blacksmith once copper ore or a bar is found"): at an anvil on the hero's ground, across it from the hearth,
## the way the hero comes left free. null: there is none, or it is evening.
static func place_of_smith() -> Variant:
	if not Play.S.did.has("talk:arnor:copper") or Play.S.day.t < 7.0 or Play.S.day.t > 18.5: return null
	for q: Variant in Play.pieces("anvil"):
		var h: Variant = hearth(q)
		if h == null or not Ch1.mine(q): continue
		var from := atan2(q.x - h.x, q.z - h.z)
		for a: float in [0.0, 0.8, -0.8, 1.6, -1.6]:
			var x: float = q.x + sin(from + a) * SMITH
			var z: float = q.z + cos(from + a) * SMITH
			if Build.bars(x, z, q.y + 0.5) != null: continue
			if Things.near(x, z).any(func(s: Array) -> bool: return str(s[5]) != "arnor" and Vector2(s[0] - x, s[1] - z).length() < s[2] + 0.25 and s[3] > q.y + 0.4 and s[4] < q.y + 1.5): continue
			return {"x": x, "z": z, "y": maxf(Build.floor_at(x, z, q.y + 0.3), Land.height(x, z)), "yaw": atan2(q.x - x, q.z - z)}
	return null

const SMITH := 0.86           ## so far from the middle of the anvil he stands

static func quick(place: String) -> float:
	if not KIND.has(place) or Main.it == null: return 1.0
	var q: Variant = by(place)
	return (ROOFED if q and Ch1._roofed({"x": q.x, "y": q.y, "z": q.z}) else 1.0) * (HELPED if place != "clamp" and helped() else 1.0)

## Something is finished at one of them.
static func made(r: Dictionary) -> void:
	if r.get("at") != "anvil": return
	Play.did("forged")
	var bars := 0
	for k: String in ["ironBar", "copperBar"]: bars += int(r.c.get(k, 0))
	if helped() and bars >= SPARE: Play.give("ironBar" if r.c.has("ironBar") else "copperBar", 1)

# ---- at the anvil: he turns to it, the hammer in his hand, and strikes the hot iron as long as the work takes ----

const BEAT := 0.62           ## seconds between two heavy blows, as smith.strike beats
const FIRST := 0.72          ## when the first of them lands
const NEAR := 0.80           ## so far from the middle of the anvil he stands
const LANDS := 0.40          ## this part of a blow is over when it lands
static var _blow := 0
static var _iron: MeshInstance3D

static func work(job: Dictionary) -> void:
	if job.is_empty() or job.r.get("at") != "anvil": return
	var h: Hero = Main.it.hero
	var q: Variant = by("anvil")
	if q == null: return
	var top := Vector3(q.x, q.y + Data.mesh("anvil").get_aabb().end.y, q.z)
	if _iron == null:
		_blow = 0
		Play.work("smithHammer")
		var way := Vector2(q.x - h.p.x, q.z - h.p.z)      # he steps up to it, or back from it
		var gap := way.length() - NEAR
		if absf(gap) > 0.06: h.step = {"x": way.normalized().x * gap / 0.36, "z": way.normalized().y * gap / 0.36, "t": 0.36}
		_iron = MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.19, 0.016, 0.032)
		_iron.mesh = b
		var m := StandardMaterial3D.new()
		m.albedo_color = Color("7a2a12")
		m.emission_enabled = true
		m.emission = Color("ff6a1e")
		_iron.material_override = m
		_iron.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		Main.it.add_child(_iron)
		_iron.position = top + Vector3(0, 0.008, 0)
		_iron.rotation.y = float(q.get("a", 0.0)) + PI / 2.0 + 0.25
	h.turn_to = atan2(q.x - h.p.x, q.z - h.p.z)
	(_iron.material_override as StandardMaterial3D).emission_energy_multiplier = lerpf(1.5, 0.55, clampf(job.t / job.dur, 0.0, 1.0))
	var k := floori((job.t - FIRST + BEAT * LANDS) / BEAT) + 1
	if k <= _blow or job.t > job.dur - BEAT * 0.5: return
	_blow = k
	if h.one.has("blow") or h.is_("hurt"): return
	h.act("overhead", {"track": Strokes.TRACK.knock, "dur": BEAT, "hit": LANDS, "k": 34.0, "smith": true, "slow": 0.4, "on": func() -> void:
		if _iron == null: return
		Bits.burst("spark", _iron.position + Vector3(0, 0.02, 0), 16, 0.05, 0.8)
		_iron.scale = Vector3(1.0 + minf(0.5, _blow * 0.05), 1.0, 1.0)})      # it is drawn out under the hammer

static func rest() -> void:
	_blow = 0
	if _iron:
		_iron.queue_free()
		_iron = null
	if Play.tool is String and Play.tool == "smithHammer": Play.work(null)

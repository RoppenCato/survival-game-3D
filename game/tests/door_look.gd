extends "res://tests/footing.gd"
## Whether every door of a water opens and lets a man through, looked at in the shapes as they are drawn: the leaf is swung in twelve steps and meets nothing, not the ground either;
## a man's breadth through it, a step within and a step without, is free; and the ground before it lies no more than a high step under or over its sill. A fault names the door, the place and what is in the way.
##   LIGHT=1 GODOT="--headless" sh tools/run.sh [water=south] bot=door_look opens=1 [n=200]
## Then how light it is inside the doors under the lanes' roofs, measured and seen (not with opens=1):   T=120 sh tools/run.sh water=north bot=door_look most=110 out=C:/folder [only=oddny,olvir] [all=1]
const STEP := 0.55         ## the highest step up to a door, or down from it (mine: two of a stair's)
const HINGE := 0.22        ## so near its hinge the leaf brushes the frame it hangs in
const RUBS := 0.15         ## what its edge may cut into the post it shuts against, in a house's own shape
const REVEAL := 0.60       ## and so far from its hinge it may meet the side of the opening in a thick wall, or the shoulder of an arch: told, no fault
const WITHIN := 1.1        ## so far in and out a man's breadth must be free
const WITHOUT := 1.3
var _hit := ""

func play() -> void:
	_lay_out()
	_doors_open()
	if main.args.has("opens"): return
	await _how_light()

var _rubbed := {}

func _doors_open() -> void:
	var bad := []
	var rubs := {}
	for d: Village.Door in Village.doors:
		if d.held or d.lot.get("ruin"): continue
		_rubbed = {}
		var why := _strikes(d)
		for q: String in _rubbed: rubs[q] = rubs.get(q, 0) + 1
		if why == "": why = _barred(d)
		if why == "": why = _stands_off(d)
		if why: bad.append([d, why])
	want(bad.is_empty(), "%d doors, each opens and lets a man through: %d do not" % [Village.doors.size(), bad.size()])
	if rubs: say("   leaves that cut a little into their own frame or reveal: %s" % ", ".join(rubs.keys().map(func(q): return "%s %d" % [q, rubs[q]])))
	for b: Array in bad.slice(0, int(main.args.get("n", "40"))):
		var d: Village.Door = b[0]
		say("   the door of %s%s at %.1f, %.2f, %.1f, looking %.0f, %s%s" % [d.lot.get("id", "?"), " " + str(d.lot.name) if d.lot.get("name") else "", d.x, d.y, d.z, rad_to_deg(d.a), b[1], _where(Vector3(d.x, d.y, d.z))])

## Its leaf, from its hinge to its edge at three heights, swung open: what it meets first.
func _strikes(d: Village.Door) -> String:
	var own := Things.index(d.q[0], int(d.q[1]))
	if _shape(d.q[0]) == null: return ""
	var b: AABB = _boxes[d.q[0]]
	var along := Vector3(b.end.x if b.end.x > -b.position.x else b.position.x, 0, 0) if b.size.x > b.size.z else Vector3(0, 0, b.end.z if b.end.z > -b.position.z else b.position.z)
	for i in range(1, 13):
		var at := Transform3D(d.shut.basis.rotated(Vector3.UP, Village.SWING * i / 12.0), d.shut.origin)
		var out := at.basis * along
		var long := out.length()
		if long < 0.4: return ""      # (a hatch)
		var low := at.origin.y + b.position.y * at.basis.y.length()
		var high := at.origin.y + b.end.y * at.basis.y.length()
		var edge := at.origin + out * ((long - 0.04) / long)
		var ground_ := Land.height(edge.x, edge.z)
		if ground_ > low + 0.10 and Houses.room_at(edge.x, edge.z) == null: return "opens into the ground, %.0f cm of it" % ((ground_ - low) * 100.0)
		for k: float in [0.18, 0.5, 0.85]:
			var y := lerpf(low, high, k) - at.origin.y
			var from := at.origin + out * (HINGE / long) + Vector3.UP * y
			var hit := _crossed(from, edge + Vector3.UP * y, own)      # (hit is counted from HINGE)
			if hit == INF: continue
			if _boxes[_hit].get_longest_axis_size() > 3.5 and (hit + HINGE > long - RUBS or hit + HINGE < REVEAL):
				_rubbed[_hit] = _rubbed.get(_hit, 0) + 1
				continue
			if hit < long - HINGE - 0.05: return "opens into %s, %.0f%% of the way open, %.0f cm from its edge and %.1f m up" % [_hit, 100.0 * i / 12.0, 100.0 * (long - HINGE - hit), lerpf(low, high, k) - d.y]
	return ""

## Through it at a man's hip and breast, his middle and a hand and a half to either side.
func _barred(d: Village.Door) -> String:
	var own := Things.index(d.q[0], int(d.q[1]))
	var out := Vector3(sin(d.a), 0, cos(d.a))
	var side := Vector3(out.z, 0, -out.x)
	for y: float in [0.75, 1.3]:
		for s: float in [0.0, 0.16, -0.16]:
			var from := Vector3(d.x, d.y + y, d.z) - out * WITHIN + side * s
			var hit := _crossed(from, from + out * (WITHIN + WITHOUT), own)
			if hit < INF: return "opens onto %s, %.0f cm %s it" % [_hit, absf(hit - WITHIN) * 100.0, "within" if hit < WITHIN else "before"]
	return ""

## The ground, a stair or a floor before it.
func _stands_off(d: Village.Door) -> String:
	var p := Vector3(d.x + sin(d.a) * 0.75, d.y + 0.5, d.z + cos(d.a) * 0.75)
	var under := _under_it(Things.index(d.q[0], int(d.q[1])), p) - d.y
	return "" if absf(under) <= STEP else "has %s %.0f cm %s its sill" % [_met if _met else "the ground", absf(under) * 100.0, "under" if under < 0.0 else "over"]

## How far along the way from one point to the other something drawn is met, INF if nothing is; _hit says what.
func _crossed(from: Vector3, to: Vector3, but: int) -> float:
	var least := INF
	var seen := {}
	for q: Vector3 in [from, from.lerp(to, 0.5), to]:
		var c := Vector2i(floori(q.x / CELL), floori(q.z / CELL))
		if seen.has(c): continue
		seen[c] = true
		for o: int in _near.get(c, PackedInt32Array()):
			if o == but: continue
			var k: Things.Kind = Things._list[Things.kind_of[o]]
			if k.leafy or k.tree or Things.off[o] & 1: continue
			var at := Things.xf(o)
			if absf(at.basis.determinant()) < 1e-6: continue
			var m := _shape(k.name)
			if m == null: continue
			var back := at.affine_inverse()
			var a := back * from
			var b := back * to
			if not (_boxes[k.name] as AABB).intersects_segment(a, b): continue
			var hit := m.intersect_segment(a, b)
			if not hit: continue
			var far := from.distance_to(at * (hit.position as Vector3))
			if far < least:
				least = far
				_hit = k.name
	return least

func _how_light() -> void:
	var only: PackedStringArray = (main.args.get("only", "oddny,olvir") as String).split(",")
	Play.S.day.t = 13.0
	var least := 1.0
	for d: Village.Door in Village.doors:
		if not d.lot.id in ["house", "longhouse"]: continue
		var o := Vector2(sin(d.a), cos(d.a))
		var by := Vector2(d.x, d.z) - o
		if not str(d.lot.get("name", "")) in only and least < 1.0 and not main.args.has("all"): continue
		h().p = Vector3(by.x, d.y, by.y)
		d.open = 1.0
		Things.it.tick(h().p, true)
		for i in 60:
			Lights.tick(0.1)
			await get_tree().process_frame
			if Lights.it._task < 0 and i > 20: break
		var k := Lights.at(by.x, by.y)
		least = minf(least, k)
		say("%s (%.1f, %.1f) turned %.2f: %.2f a metre inside its door, %.2f before it" % [d.lot.get("name", "-"), d.x, d.z, d.a, k, Lights.at(d.x + o.x * 2.5, d.z + o.y * 2.5)])
		if not str(d.lot.get("name", "")) in only: continue
		var c := Vector2(d.x, d.z) + o * 3.2
		await tp(c.x, c.y, d.x, d.z)
		await secs(2.0)
		d.open = 1.0
		await pic("door_" + d.lot.name, {"dist": 3.6, "pitch": 0.06})
		await tp(by.x - o.x * 0.6, by.y - o.y * 0.6, by.x - o.x * 5.0, by.y - o.y * 5.0)
		await secs(2.5)
		await pic("inside_" + d.lot.name, {"dist": 1.2, "pitch": 0.05})
	say("the darkest of them has %.2f of the day; how it looks is for the eye: they are lit by hearth and lamps" % least)

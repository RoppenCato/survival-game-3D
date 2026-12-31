extends Bot
## Does every thing of home water stand on its ground? Under eight sides of each the lowest part of its foot is held against the ground there, with the bending its shader
## gives it (thing.gdshaderinc); air that is there on level ground too does not count. A side more than 5 cm over the ground hangs.
## What hangs by that measure is looked at once more against what is really drawn under it (a crate on a crate, a bed on a loft, rock on rock), and then judged: it FLOATS if no side of
## it comes nearer than FLOATS to anything, and it GAPES if one side stands more than GAPES in the air though another touches. Each of those is a fault, with its name, its place and how much.
##   LIGHT=1 GODOT="--headless" sh tools/run.sh [water=south] bot=footing [n=25] [kind=juniper] [list=1]      half a minute, no card; list=1: also whatever hangs by the first measure and stands by the second

const SIDES := 8
const MOST := 0.05
const RIB := 1.2
const FLOATS := 0.05     ## on every side so much and more: one sees under it, and a shadow that does not meet it
const FACE := 3.0         ## a rock that comes out of a slope may lean out over it, so far; more than that is told and no fault, as long as one side of it is held
const HUNG := ["deco", "toolRail", "raidAxe", "iTools", "iBand", "Tongs"]      ## indoors these hang on the wall, whatever stands below them
const GAPES := 0.30      ## on one side, where the ground falls away from it (mine: a foot high; a tub or a rack on a slope has as much)
## What does not stand on the ground: it hangs on a wall or a line, floats, or lies on a table or in another thing.
const NOT := ["lily", "wall", "Wall", "sail", "lantern", "caveMouth", "hideOn", "iLamp", "fishDried", "wreckedBoat",
	"_shake", "_tile", "_thatch", "_turf", "_board", "flowerBox", "laundry", "city_sign", "city_awning", "city_banner", "city_herbs", "city_door", "city_cellarLight", "backGallery", "cragGreen", "shopsign", "Grate", "ship_"]      # a town house's roof is a thing of its own, on its walls; a grate hangs drawn up in its gate; a cellar's light and a gallery behind a house are held by the wall, as ivy is by the rock's face; a ship lies on the water

var _feet := {}      # a kind's foot: for each side its points and how far over level ground the lowest of them is

func play() -> void:
	var list := []
	var laid := []      # what lies on a table, a counter or a shelf
	var by := {}
	var seen := 0
	var only: String = main.args.get("kind", "")
	for n: String in Things.kinds:
		if (only and not n.begins_with(only)) or NOT.any(func(q): return n.contains(q)) or _built(n): continue
		var k: Things.Kind = Things.kinds[n]
		for i in Things.count(n):
			var g := Things.index(n, i)
			if Things.off[g] & 1 or Things.raw[g * 16 + 9] > Land.UNDER: continue
			var at := Things.xf(g)
			if Houses.lift(at.origin.x, at.origin.z) > 0.0 and at.origin.y > ground(at.origin) + 0.3:      # on a wall or a shelf
				if at.basis.y.normalized().y > 0.95 and not HUNG.any(func(q): return n.contains(q)): laid.append([0.0, n, i, at.origin, 1.0, at.origin.y - ground(at.origin)])
				continue
			if _afloat(n, at.origin): continue
			seen += 1
			var air := over(k, at)
			if air <= MOST: continue
			by[n] = [by.get(n, [0, 0.0])[0] + 1, maxf(by.get(n, [0, 0.0])[1], air)]
			list.append([air, n, i, at.origin, Land.normal(at.origin.x, at.origin.z).y, at.origin.y - ground(at.origin)])
	list.sort_custom(func(a, b): return a[0] > b[0])
	say("%d things looked at, %d hang by more than %d cm over the ground and the floors" % [seen, list.size(), roundi(MOST * 100.0)])
	_judge(list, laid)
	if not main.args.has("list"): return
	for q in list.slice(0, int(main.args.get("n", "25"))):
		say("%5.2f m  %s #%d at %.1f, %.1f, %.1f; the slope %.2f, its middle %.2f over the ground" % [q[0], q[1], q[2], q[3].x, q[3].y, q[3].z, q[4], q[5]])
	var names := by.keys()
	names.sort_custom(func(a, b): return by[a][0] > by[b][0])
	say(", ".join(names.map(func(n): return "%s %d (%.2f)" % [n, by[n][0], by[n][1]])))

# ---------------------------------------------------------------- judged against what is drawn

const CELL := 4.0
var _near := {}      # by square of CELL metres: the row numbers of what stands there, everything, houses too
var _meshes := {}    # a kind's shape, for a plumb line through it

var _boxes := {}

func _judge(list: Array, laid: Array) -> void:
	_lay_out()
	var bad := []
	var by := {}
	var out_ := 0
	for q: Array in laid:      # with nothing drawn within a foot and a half under it, it hangs on the wall and is not looked at
		var air := _air(Things.index(q[1], q[2])).x
		if air <= FLOATS or air > 0.45: continue
		bad.append([air, "floats", q])
		by[q[1]] = [by.get(q[1], [0, 0.0])[0] + 1, maxf(by.get(q[1], [0, 0.0])[1], air)]
	for q: Array in list:
		var g := Things.index(q[1], q[2])
		var air := _air(g)
		var most := FACE if q[1].contains("crag") or q[1].begins_with("cliff") or q[1].contains("crane") else GAPES      # (a crane's arm is out over the water)
		if air.x <= FLOATS and air.y <= most or _climbs(g) or _hangs(g) or _lies_on(g): continue
		var how := "floats" if air.x > FLOATS else "gapes"
		if how == "gapes" and most == FACE:
			out_ += 1
			continue
		var a := air.x if how == "floats" else air.y
		bad.append([a, how, q])
		if not by.has(q[1]): by[q[1]] = [0, 0.0]
		by[q[1]] = [by[q[1]][0] + 1, maxf(by[q[1]][1], a)]
	bad.sort_custom(func(a, b): return a[0] > b[0])
	if out_: say("%d rocks lean out more than %.0f m over what is under them, held on one side" % [out_, FACE])
	want(bad.is_empty(), "every thing stands on something, %d on tables and shelves among them: %d do not" % [laid.size(), bad.size()])
	for b: Array in bad.slice(0, int(main.args.get("n", "25"))):
		say("   %s by %.0f cm: %s #%d at %.1f, %.2f, %.1f%s" % [b[1], b[0] * 100.0, b[2][1], b[2][2], b[2][3].x, b[2][3].y, b[2][3].z, _where(b[2][3]) + _over_what(b[2])])
	var names := by.keys()
	names.sort_custom(func(a, b): return by[a][0] > by[b][0])
	if bad.size(): say("   " + ", ".join(names.map(func(n): return "%s %d (%.0f cm)" % [n, by[n][0], by[n][1] * 100.0])))

func _over_what(q: Array) -> String:
	var g := Things.index(q[1], q[2])
	var y := _under_it(g, q[3])
	return "; under its middle %s, %.0f cm down" % [_met if _met else "the ground or a floor", (q[3].y - y) * 100.0]

static func _where(p: Vector3) -> String:
	var room: Variant = Houses.room_at(p.x, p.z)
	var v: Variant = Village.place_at(p.x, p.z)
	return (", in a %s" % room.lot.id if room and room.get("lot") else "") + (", %s" % v.name if v else "")

func _lay_out() -> void:
	for n: String in Things.kinds:
		var b := Things.box(n)
		var r := 0.0      # (the list has x, y, z of the older shapes and x, z, y of ours: whichever is the greater)
		for j in 3: r = maxf(r, maxf(absf(b[0][j]), absf(b[1][j])) * (1.42 if j < 2 else 1.0))
		for i in Things.count(n):
			var g := Things.index(n, i)
			if Things.off[g] & 1 or Things.raw[g * 16 + 9] > Land.UNDER: continue
			var at := Things.xf(g)
			var far := r * maxf(at.basis.x.length(), at.basis.z.length())
			for x in range(floori((at.origin.x - far) / CELL), floori((at.origin.x + far) / CELL) + 1):
				for z in range(floori((at.origin.z - far) / CELL), floori((at.origin.z + far) / CELL) + 1):
					var c := Vector2i(x, z)
					if not _near.has(c): _near[c] = PackedInt32Array()
					_near[c].append(g)

func _shape(n: String) -> TriangleMesh:
	if not _meshes.has(n):
		var m := Data.mesh(n, 0)
		_meshes[n] = m.generate_triangle_mesh() if m else null
		_boxes[n] = m.get_aabb().grow(0.01) if m else AABB()
	return _meshes[n]

## The least and the most air under a thing's sides, over the ground, a floor, trodden earth, or whatever is drawn under it.
func _air(g: int) -> Vector2:
	var k: Things.Kind = Things._list[Things.kind_of[g]]
	var at := Things.xf(g)
	var size := at.basis.y.length()
	var borne := at.origin.y - Land.height(at.origin.x, at.origin.z) > MOST      # on a floor or on another thing: what juts out over its edge by a hand or two stands all the same
	var least := INF
	var most := -INF
	for side in foot(k.name):
		var here := INF
		for p: Vector3 in side.points:
			var q := at * p
			q.y -= side.air * size
			for back: float in [0.0, 0.15, 0.35] if borne else [0.0]:
				var o := Vector3(at.origin.x, q.y, at.origin.z)
				here = minf(here, q.y - _under_it(g, q.move_toward(o, back)))
		least = minf(least, here)
		most = maxf(most, here)
	return Vector2(least, most)

## Turned on its side or on its head, higher than a man's hip: a sheaf or a fish on a wall.
func _hangs(g: int) -> bool:
	var at := Things.xf(g)
	return at.basis.y.normalized().y < 0.5 and at.origin.y - ground(at.origin) > 1.0

## It lies on other things with its flanks, with air under its keel: a log in the groove between two, a pine on trestles. They must bear it on two sides that lie a quarter round and more from each other.
func _lies_on(g: int) -> bool:
	var k: Things.Kind = Things._list[Things.kind_of[g]]
	if k.tree or k.leafy: return false      # (boughs that touch the next tree bear nothing)
	var at := Things.xf(g)
	var made := Data.mesh(k.name, 0).surface_get_arrays(0)
	var v: PackedVector3Array = made[Mesh.ARRAY_VERTEX]
	var turned := at.basis.inverse().transposed()
	var on := []
	for i in range(0, v.size(), maxi(1, v.size() / 1500)):
		var p := at * v[i] - at.origin
		var side := posmod(floori(atan2(p.z, p.x) / TAU * SIDES), SIDES)
		if side in on or (turned * (made[Mesh.ARRAY_NORMAL][i] as Vector3)).normalized().y > -0.2: continue      # what looks down, however the thing is tilted
		if at.origin.y + p.y - _drawn_under(g, at.origin + p, -INF) < FLOATS + 0.02: on.append(side)
	return on.any(func(a: int) -> bool: return on.any(func(b: int) -> bool: return absi(a - b) >= SIDES / 4 and absi(a - b) <= SIDES - SIDES / 4))

## What a plumb line from a hand's breadth over the point meets first.
func _under_it(g: int, p: Vector3) -> float:
	var y := maxf(Land.height(p.x, p.z), Things.slab_at(p.x, p.z, p.y))
	var room: Variant = Houses.room_at(p.x, p.z)
	if room and room.get("lot") and (not room.lot.get("floor") or room.lot.get("earth")) and room.y + 0.09 < p.y + 0.3: y = maxf(y, room.y + 0.09)      # (Village._earth)
	_met = ""
	return _drawn_under(g, p, y)

var _met := ""       ## what the last plumb line came down on, "" for the ground or a floor

## The other things alone, from y up.
func _drawn_under(g: int, p: Vector3, y: float) -> float:
	for o: int in _near.get(Vector2i(floori(p.x / CELL), floori(p.z / CELL)), PackedInt32Array()):
		if o == g: continue
		var at := Things.xf(o)
		if absf(at.basis.determinant()) < 1e-6: continue
		var back := at.affine_inverse()
		var from := back * (p + Vector3.UP * 0.15)
		var to := back * Vector3(p.x, maxf(y, p.y - 9.0), p.z)
		var name_: String = Things._list[Things.kind_of[o]].name
		var m := _shape(name_)
		if m == null or not (_boxes[name_] as AABB).intersects_segment(from, to): continue
		var hit := m.intersect_segment(from, to)
		if hit and (at * (hit.position as Vector3)).y > y:
			y = (at * (hit.position as Vector3)).y
			_met = name_
	return y

## Hops and other green on a pole of its own: it holds on to that.
func _climbs(g: int) -> bool:
	var k: Things.Kind = Things._list[Things.kind_of[g]]
	if not k.leafy: return false
	var p := Things.xf(g).origin
	for o: int in _near.get(Vector2i(floori(p.x / CELL), floori(p.z / CELL)), PackedInt32Array()):
		if Things._list[Things.kind_of[o]].name.begins_with("bPost") and Vector2(Things.xf(o).origin.x - p.x, Things.xf(o).origin.z - p.z).length() < 0.2: return true
	return false

## A piece of a house (bRoof_1) or of its furnishing (iFood_2): it stands on the piece under it, hangs on a wall or lies in the loft.
static func _built(n: String) -> bool: return n[0] in ["b", "h", "i"] and n[1] == n[1].to_upper() or n.begins_with("home")

## Driftwood and kelp out in the water lie on it.
static func _afloat(n: String, p: Vector3) -> bool: return (n.begins_with("driftwood") or n.begins_with("kelpHeap")) and Land.height(p.x, p.z) < -0.1

## The ground, or a floor within half a metre of the height asked about.
static func ground(p: Vector3) -> float: return maxf(Land.height(p.x, p.z), Things.slab_at(p.x, p.z, p.y))

## How far the side that hangs most is over its ground.
func over(k: Things.Kind, at: Transform3D) -> float:
	var size := at.basis.y.length()
	var bend := Vector4.ZERO
	var mid := Land.height(at.origin.x, at.origin.z)
	if k.foot > 0.0:
		bend = Vector4(k.foot * (size if k.foot_k else 1.0), mid, k.foot_z, k.foot_w)
		if k.leafy: bend.w *= smoothstep(0.35, 0.7, Land.normal(at.origin.x, at.origin.z).y)
	var worst := -INF
	if k.foot_z == 2.0:      # its underside is drawn down to the wall by up to 1.2 m and a little (ribAt)
		for side in foot(k.name):
			var p: Vector3 = at * side.points[0]
			worst = maxf(worst, p.y - Land.height(p.x, p.z) - RIB)
		return worst
	for side in foot(k.name):
		var least := INF
		for p: Vector3 in side.points:
			var q := at * p
			var h := q.y - at.origin.y
			var under := Land.height(q.x, q.z)
			if h <= bend.x:
				var d := under - bend.y
				if bend.z > 0.5: d = minf(d, 0.0)
				q.y += clampf(d, -1.6, 1.6) * bend.w * (1.0 - smoothstep(bend.x * 0.12, bend.x, h))
			least = minf(least, q.y - (under if under > at.origin.y - 0.02 else ground(q)))
		worst = maxf(worst, least - side.air * size)
	return worst

## The points a kind stands on: in each of eight sides, among what is near its lowest and reaches out, the lowest dozen. Of a cliff's shelf the
## whole underside; the stones of an outcrop each stand for themselves.
func foot(n: String) -> Array:
	if _feet.has(n): return _feet[n]
	var v: PackedVector3Array = Data.mesh(n, 0).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	if Things.kinds.has(n) and Things.kinds[n].tree: v = PackedVector3Array(Array(v).filter(func(p: Vector3) -> bool: return Vector2(p.x, p.z).length() < 1.5))      # its root: a bough that hangs to the ground beside it bears nothing
	var band := clampf(tall(n) * 0.06, 0.05, 0.14)
	var got := []
	if n.begins_with("cliff_"):
		got = _underside(n)
	elif n.begins_with("rockFormation"):
		for part: PackedVector3Array in _blocks(n):
			if _low(part) < 0.3: got.append_array(_sides(part, 0.14))
	else: got = _sides(v, band - minf(0.0, _low(v)))
	_feet[n] = got
	return got

func _low(v: PackedVector3Array) -> float:
	var low := INF
	for p in v: low = minf(low, p.y)
	return low

func _sides(v: PackedVector3Array, band: float) -> Array:
	var top := _low(v) + band
	var mid := Vector2.ZERO
	var many := 0
	for p in v:
		if p.y <= top:
			mid += Vector2(p.x, p.z)
			many += 1
	mid /= maxf(1.0, many)
	var got := []
	for s in SIDES:
		var here := []
		var reach := 0.0
		for p in v:
			if p.y > top or posmod(floori((atan2(p.z - mid.y, p.x - mid.x) / TAU) * SIDES), SIDES) != s: continue
			here.append(p)
			reach = maxf(reach, Vector2(p.x - mid.x, p.z - mid.y).length())
		here = here.filter(func(p): return Vector2(p.x - mid.x, p.z - mid.y).length() > reach * 0.7)
		if here.is_empty(): continue
		here.sort_custom(func(a, b): return a.y < b.y)
		got.append({points = here.slice(0, 12), air = maxf(0.0, here[0].y)})
	return got

## What looks down, a point for each quarter of a metre; none of it may be free of the wall.
func _underside(n: String) -> Array:
	var a := Data.mesh(n, 0).surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var up: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var cells := {}
	for i in v.size():
		if up[i].y > -0.35 or v[i].z < -0.6: continue
		var c := Vector3i((v[i] * 4.0).floor())
		if not cells.has(c) or v[i].z > cells[c].z: cells[c] = v[i]
	return cells.values().map(func(p): return {points = [p], air = 0.0})

## The pieces of a shape that do not hang together.
func _blocks(n: String) -> Array:
	var a := Data.mesh(n, 0).surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(v.size()))
	var at := {}
	var of := PackedInt32Array()
	var up := PackedInt32Array()
	of.resize(v.size())
	for i in v.size():
		var k := Vector3i((v[i] * 500.0).round())
		if not at.has(k):
			at[k] = up.size()
			up.append(up.size())
		of[i] = at[k]
	for t in range(0, ix.size(), 3):
		var one := _root(up, of[ix[t]])
		for j in [1, 2]: up[_root(up, of[ix[t + j]])] = one
	var got := {}
	for i in v.size():
		var r := _root(up, of[i])
		if not got.has(r): got[r] = []
		got[r].append(v[i])
	return got.values().map(func(l): return PackedVector3Array(l))

static func _root(up: PackedInt32Array, i: int) -> int:
	while up[i] != i: i = up[i]
	return i

static func tall(n: String) -> float: return float(Things.box(n)[1][2])

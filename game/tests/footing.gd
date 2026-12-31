extends Bot
## Does every thing of home water stand on its ground? Under eight sides of each the lowest part of its foot is held against the ground there, with the bending its shader
## gives it (thing.gdshaderinc); air that is there on level ground too does not count. A side more than 5 cm over the ground hangs.
##   sh tools/run.sh bot=footing out=C:/folder [n=25] [kind=juniper]      the worst of them, and how many of each kind

const SIDES := 8
const MOST := 0.05
const RIB := 1.2
## What does not stand on the ground: it hangs on a wall or a line, floats, or lies on a table or in another thing.
const NOT := ["lily", "wall", "Wall", "sail", "lantern", "caveMouth", "hideOn", "iLamp", "fishDried", "wreckedBoat"]

var _feet := {}      # a kind's foot: for each side its points and how far over level ground the lowest of them is

func play() -> void:
	var list := []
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
			if Houses.lift(at.origin.x, at.origin.z) > 0.0 and at.origin.y > ground(at.origin) + 0.3: continue      # on a wall or a shelf
			if _afloat(n, at.origin): continue
			seen += 1
			var air := over(k, at)
			if air <= MOST: continue
			by[n] = [by.get(n, [0, 0.0])[0] + 1, maxf(by.get(n, [0, 0.0])[1], air)]
			list.append([air, n, i, at.origin, Land.normal(at.origin.x, at.origin.z).y, at.origin.y - ground(at.origin)])
	list.sort_custom(func(a, b): return a[0] > b[0])
	say("%d things looked at, %d hang by more than %d cm" % [seen, list.size(), roundi(MOST * 100.0)])
	for q in list.slice(0, int(main.args.get("n", "25"))):
		say("%5.2f m  %s #%d at %.1f, %.1f, %.1f; the slope %.2f, its middle %.2f over the ground" % [q[0], q[1], q[2], q[3].x, q[3].y, q[3].z, q[4], q[5]])
	var names := by.keys()
	names.sort_custom(func(a, b): return by[a][0] > by[b][0])
	say(", ".join(names.map(func(n): return "%s %d (%.2f)" % [n, by[n][0], by[n][1]])))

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

class_name Brush
## Plants he goes through: each bends from its foot like springy twigs, parts a little to both sides of him, and swings back behind him.
## Nothing in a plant is stretched: a leaf moves whole (its middle is in CUSTOM1, see whole()). The bending itself is in shaders/thing.gdshaderinc, "push".

class Plant:
	var rids: Array[RID]
	var at: Vector2
	var y := 0.0
	var wide := 0.6       ## metres from its middle to its outermost twigs
	var tall := 1.0
	var bend := Vector2.ZERO   ## how far it leans, in metres for each metre up
	var speed := Vector2.ZERO
	var part := 0.0
	var way := 0.0        ## the way he went through it

const CELL := 3.0
const MOST := 0.62

static var cells := {}
static var moving: Array[Plant] = []
static var walkers := []          ## [place, velocity] of others than him, given anew each frame by who has them
static var _was := Vector3.INF
static var _drag := Vector2.ZERO
static var _drag_v := Vector2.ZERO

static func start() -> void:
	cells = {}
	moving = []
	walkers = []
	_was = Vector3.INF
	_drag = Vector2.ZERO
	_drag_v = Vector2.ZERO

static func add(t: Things.Thing, box: AABB) -> void:
	var p := Plant.new()
	p.rids = t.rids
	p.at = Vector2(t.at.origin.x, t.at.origin.z)
	p.y = t.at.origin.y
	var k := t.at.basis.get_scale().y
	p.wide = maxf(box.size.x, box.size.z) * 0.5 * k
	p.tall = maxf(0.2, box.end.y * k)
	var c := Vector2i(floori(p.at.x / CELL), floori(p.at.y / CELL))
	if not cells.has(c): cells[c] = []
	cells[c].append(p)

static func tick(dt: float, him: Vector3) -> void:
	if dt <= 0.0: return
	var v := Vector2.ZERO
	if _was != Vector3.INF and him.distance_to(_was) < 2.0:
		v = Vector2(him.x - _was.x, him.z - _was.z) / dt
	_was = him
	var touched := {}
	_touch(him, v, touched)
	for w in walkers: _touch(w[0], w[1], touched)
	walkers.clear()
	for p: Plant in touched:
		if not p in moving:
			moving.append(p)
			Ears.brushed(p, him, v)
	for i in range(moving.size() - 1, -1, -1):
		var p := moving[i]
		var to: Vector2 = touched.get(p, Vector2.ZERO)
		var on: bool = touched.has(p)
		# held aside while he is in it; let go, it swings back past the middle a few times
		var w := 13.0 if on else 8.5 + 2.5 / p.tall
		var ease_ := 0.8 if on else 0.17
		p.speed += ((to - p.bend) * w * w - p.speed * 2.0 * ease_ * w) * dt
		p.bend = (p.bend + p.speed * dt).limit_length(MOST)
		p.part += ((1.0 if on else 0.0) - p.part) * minf(1.0, dt * (9.0 if on else 4.0))
		if not on and p.bend.length() < 0.004 and p.speed.length() < 0.03 and p.part < 0.01:
			_show(p, Vector4.ZERO)
			moving.remove_at(i)
			continue
		_show(p, Vector4(p.bend.x, p.bend.y, p.part, p.way))
	# the low branches of the trees are drawn along by him, and spring back
	var pull := v.limit_length(4.0) * 0.055
	_drag_v += ((pull - _drag) * 90.0 - _drag_v * 7.0) * dt
	_drag += _drag_v * dt
	RenderingServer.global_shader_parameter_set("uDrag", _drag)

static func _touch(at: Vector3, v: Vector2, into: Dictionary) -> void:
	var c := Vector2i(floori(at.x / CELL), floori(at.z / CELL))
	var here := Vector2(at.x, at.z)
	for i in range(-1, 2):
		for j in range(-1, 2):
			for p: Plant in cells.get(c + Vector2i(i, j), []):
				var d := here - p.at
				var l := d.length()
				var reach := p.wide + 0.22
				if l > reach or absf(at.y - p.y) > p.tall + 0.4: continue
				var deep := smoothstep(0.0, 0.55, reach - l)
				var go := minf(1.0, v.length() / 2.2)
				if go > 0.2 and p.part < 0.3: p.way = atan2(v.y, v.x)
				var off := -d / maxf(l, 0.12) * minf(1.0, l / 0.35)   # away from him, and along with him
				var to := (off * 0.30 + v.normalized() * 0.34 * go) * deep
				into[p] = into.get(p, Vector2.ZERO) + to

static func _show(p: Plant, q: Vector4) -> void:
	for r in p.rids: RenderingServer.instance_geometry_set_shader_parameter(r, "push", q)

## The same shape with every leaf's own middle beside each of its corners, so that the shader can move the leaf whole.
static func whole(m: ArrayMesh) -> ArrayMesh:
	var a := m.surface_get_arrays(0)
	var p: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var id := PackedInt32Array()
	id.resize(p.size())
	var seen := {}
	var up := PackedInt32Array()
	for i in p.size():
		var k: int = seen.get(p[i], -1)
		if k < 0:
			k = up.size()
			seen[p[i]] = k
			up.append(k)
		id[i] = k
	for t in range(0, ix.size(), 3):
		var r := id[ix[t]]
		while up[r] != r: r = up[r]
		for j in 2:
			var q := id[ix[t + 1 + j]]
			while up[q] != q:
				up[q] = up[up[q]]
				q = up[q]
			up[q] = r
	var sum := {}
	for i in p.size():
		var r := id[i]
		while up[r] != r: r = up[r]
		id[i] = r
		var s: Vector4 = sum.get(r, Vector4.ZERO)
		sum[r] = s + Vector4(p[i].x, p[i].y, p[i].z, 1.0)
	var mid := PackedFloat32Array()
	mid.resize(p.size() * 3)
	for i in p.size():
		var s: Vector4 = sum[id[i]]
		mid[i * 3] = s.x / s.w
		mid[i * 3 + 1] = s.y / s.w
		mid[i * 3 + 2] = s.z / s.w
	a[Mesh.ARRAY_CUSTOM1] = mid
	var o := ArrayMesh.new()
	o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR | (Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	return o

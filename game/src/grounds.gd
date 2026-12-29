class_name Grounds
## Grounds of their own for trying something out, away from every game (Robin, 2026-12-29: "Make me an 'empy flat island with free building on'-option in the main menu"): an island made in code in the
## emptiest water there is, raised only when such a ground has been asked for. The world round it is the ordinary one.
##
## A ground is a script of its own (KINDS), with these static functions:
##   shape() -> {name, side: how wide the square of land and shallows is (a multiple of 64 m), high: Callable(Vector2) -> float, trees: [[name, x, z, size, turn]], stones: [[name, x, z, size, turn, sink]],
##               lakes: [{x, z, r, y}]}; all places from the middle of the island. high is asked by many workers at once and must only read.
##   dress()    if it has one: more things for the world, before houses and villages read theirs (raid_ground.gd)
##   begin()    the world stands: where he is, what he has, which board comes up
##   tick(dt)   each frame
##   over()     before the world goes, or the game is shut
## or, instead of shape, the constant WATER: it stands in a whole water as that is (src/waters.gd), and no island is made for it.
## and the constants BOARD: the panel that Esc opens there (src/ui.gd), and, if it is so, GRATIS := true: every piece may be built, costs nothing, and nobody forbids it.
##
## From the start screen: Main.it.ground("build"). From the command line: ground=build. Nothing is ever written over a saved game (Play.keep is off here).

const KINDS := {"build": "res://src/yard.gd", "raid": "res://src/raid_ground.gd"}
const STEP := 1.0
const BED := -5.4                ## the bottom round it: as deep as the sea is drawn at the edge of the other islands' squares, or that edge is seen
const FALL := 0.30               ## how much deeper for each metre from the shore

static var kind := ""            ## which is asked for; Main sets it before the land is made
static var part: GDScript        ## its script
static var isle: Land.Isle
static var at := Vector2.ZERO    ## the middle of the island
static var mats := {}
static var _plan := {}
static var _gratis := false

static func on() -> bool: return part != null

## In which water it stands, before anything of the world is made.
static func water() -> String: return (load(KINDS[kind]) as GDScript).get_script_constant_map().get("WATER", Waters.HOME) if KINDS.has(kind) else Waters.HOME

## Building costs nothing here, and every piece is known.
static func gratis() -> bool: return part != null and _gratis

# ---------------------------------------------------------------- the land

## By Land.start, before anything reads the map. mats: the ground's materials, by the island's number.
static func raise(into: Dictionary) -> void:
	isle = null
	part = null
	_plan = {}
	if not KINDS.has(kind): return
	part = load(KINDS[kind])
	if part.get_script_constant_map().has("WATER"): return
	_plan = part.shape()
	_gratis = part.get_script_constant_map().get("GRATIS", false)
	var side: float = _plan.side
	at = _open_water(side)
	var n := int(side / STEP) + 1
	var h := PackedFloat32Array()
	h.resize(n * n * 2)
	var rows := []
	rows.resize(n)
	var high: Callable = _plan.high
	var one := func(j: int) -> void:
		var r := PackedFloat32Array()
		r.resize(n)
		for i in n: r[i] = high.call(Vector2(i * STEP - side / 2.0, j * STEP - side / 2.0))
		rows[j] = r
	WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(one, n, -1, true, "a ground of its own"))
	for j in n:
		var r: PackedFloat32Array = rows[j]
		for i in n: h[(j * n + i) * 2] = r[i]
	_shores(h, n)
	var l := Land.Isle.new()
	l.id = Land.isles.size()
	l.name = _plan.name
	l.role = "ground"
	l.W = n
	l.N = n
	l.step = STEP
	l.x0 = at.x - side / 2.0
	l.z0 = at.y - side / 2.0
	l.x1 = l.x0 + side
	l.z1 = l.z0 + side
	l.nb = Vector4(l.x0, l.z0, side, side)
	l.ns = Vector3(STEP, n, n)
	l.h = h
	l.pw = roundi(side / 0.75)
	l.ph = l.pw
	l.bit = side / l.pw
	l.paint.resize(l.pw * l.ph * 4)
	l.own = l.paint.duplicate()
	l.aw = int(side)
	l.ah = l.aw
	l.res = l.aw / side
	l.shade.resize(l.aw * l.ah * 4)
	for i in l.aw * l.ah: l.shade[i * 4 + 3] = 255
	_under_trees(l)
	l.shade_own = l.shade.duplicate()
	l.ht = ImageTexture.create_from_image(Image.create_from_data(n, n, false, Image.FORMAT_RGF, h.to_byte_array()))
	l.st = ImageTexture.create_from_image(Image.create_from_data(l.pw, l.ph, false, Image.FORMAT_RGBA8, l.paint))
	l.tt = Land.none()
	l.at = ImageTexture.create_from_image(Image.create_from_data(l.aw, l.ah, false, Image.FORMAT_RGBA8, l.shade))
	var water := []
	for q: Dictionary in _plan.get("lakes", []): water.append({"k": "lake", "x": at.x + q.x, "z": at.y + q.z, "r": q.r, "y": q.y})
	l.info = {"id": l.id, "name": l.name, "role": l.role, "cx": at.x, "cz": at.y, "r": side / 2.0, "ramps": [], "water": water, "fences": [], "fields": [], "plots": [], "vill": []}
	Land.isles.append(l)
	isle = l
	Skerry._chart(l)
	Land.far.update(Image.create_from_data(Land.FW, Land.FN, false, Image.FORMAT_RGF, Land.FH.to_byte_array()))
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/ground.gdshader")
	for p in [["uH", l.ht], ["uS", l.st], ["uT", Land.none()], ["uA", l.at], ["NB", l.nb], ["NS", l.ns]]: m.set_shader_parameter(p[0], p[1])
	into[l.id] = m

## The squares it is drawn in, as data/squares.json has them for the others: [island, across, along, lowest, highest].
static func squares() -> Array:
	if isle == null: return []
	var L := []
	for j in range(0, isle.N - 1, 64):
		for i in range(0, isle.W - 1, 64):
			var lo := INF
			var hi := -INF
			for b in range(j, j + 65):
				for a in range(i, i + 65):
					var y := isle.h[(b * isle.W + a) * 2]
					lo = minf(lo, y)
					hi = maxf(hi, y)
			if hi > BED + 0.05: L.append([isle.id, i, j, lo, hi])
	return L

## The emptiest water of the map the sea has: the middle of a square of this side that lies as far as can be from every shore.
static func _open_water(side: float) -> Vector2:
	var best := Vector2.ZERO
	var m := -INF
	var x := Land.FX + side
	while x < minf(Land.FX + (Land.FW - 1) * Land.FS, Land.UNDER - 100.0) - side:
		var z := Land.FZ + side
		while z < Land.FZ + (Land.FN - 1) * Land.FS - side:
			var d := 420.0
			for l in Land.isles:
				d = minf(d, Vector2(maxf(0.0, maxf(l.x0 - x, x - l.x1)), maxf(0.0, maxf(l.z0 - z, z - l.z1))).length())
				if d <= m: break
			if d > m:
				m = d
				best = Vector2(x, z)
			z += 20.0
		x += 20.0
	return best

## How far each point is from the shore, over nought on land: from the points beside the water's edge outward, there and back again. The sea floor falls away with it.
static func _shores(h: PackedFloat32Array, n: int) -> void:
	var d := PackedFloat32Array()
	d.resize(n * n)
	d.fill(1e6)
	for j in n:
		for k in n:
			var c := j * n + k
			var a := h[c * 2]
			for o: int in [c + 1 if k + 1 < n else -1, c + n if j + 1 < n else -1]:
				if o < 0: continue
				var b := h[o * 2]
				if (a > 0.0) == (b > 0.0): continue
				var u := absf(a) / (absf(a) + absf(b))
				d[c] = minf(d[c], u * STEP)
				d[o] = minf(d[o], (1.0 - u) * STEP)
	var D := STEP * 1.41421
	for j in range(1, n):
		for k in range(1, n - 1):
			var c := j * n + k
			d[c] = minf(minf(d[c], d[c - 1] + STEP), minf(d[c - n] + STEP, minf(d[c - n - 1], d[c - n + 1]) + D))
	for j in range(n - 2, -1, -1):
		for k in range(n - 2, 0, -1):
			var c := j * n + k
			d[c] = minf(minf(d[c], d[c + 1] + STEP), minf(d[c + n] + STEP, minf(d[c + n - 1], d[c + n + 1]) + D))
	for c in n * n:
		var e := d[c]
		if e > 1e5: e = d[clampi(c / n, 1, n - 2) * n + clampi(c % n, 1, n - 2)] + STEP
		h[c * 2 + 1] = e if h[c * 2] > 0.0 else -e
		if h[c * 2] <= 0.0: h[c * 2] = maxf(BED, minf(h[c * 2], 0.1 - FALL * e))

## Under a tree the ground is darker, and leaves lie there.
static func _under_trees(l: Land.Isle) -> void:
	for t: Array in _plan.get("trees", []):
		var r: float = 3.4 * t[3]
		var x: float = at.x + t[1] - l.x0
		var z: float = at.y + t[2] - l.z0
		for j in range(maxi(0, floori(z - r)), mini(l.ah, ceili(z + r))):
			for i in range(maxi(0, floori(x - r)), mini(l.aw, ceili(x + r))):
				var w := 1.0 - smoothstep(r * 0.25, r, Vector2(i + 0.5 - x, j + 0.5 - z).length())
				var k := (j * l.aw + i) * 4
				l.shade[k] = maxi(l.shade[k], int(150 * w))
				l.shade[k + 2] = maxi(l.shade[k + 2], int(170 * w))

# ---------------------------------------------------------------- what stands on it

## What stops a man at a thing of nature: how wide for each size of it, how high.
const FOOT := {"birch": [0.25, 9.3], "pine": [0.35, 8.7], "oak": [0.37, 9.3], "elm": [0.35, 8.8], "boulder": [0.84, 1.0], "rockFormation": [0.57, 1.37], "rock": [0.43, 0.43], "stump": [0.3, 0.5]}

## By Main, when the things of the world are there.
static func dress() -> void:
	if part == null: return
	for t: Array in _plan.get("trees", []) + _plan.get("stones", []):
		var f: Array = FOOT.get(String(t[0]).get_slice("_", 0), [0.0, 0.0])
		Things.put(t[0], at.x + t[1], at.y + t[2], {"s": t[3], "ry": t[4], "sink": t[5] if t.size() > 5 else 0.05, "r": f[0] * t[3], "top": f[1] * t[3]})
	_plan = {}
	if part.has_method("dress"): part.dress()

## No beast is there, and no one with a word for him: by the part itself, when it begins.
static func empty() -> void:
	for b: Foe in Beasts.list.duplicate(): Beasts.gone(b)

static func begin() -> void:
	if part: part.begin()

static func tick(dt: float) -> void:
	if part: part.tick(dt)

## The world is about to be set up anew, or the game shut.
static func over() -> void:
	if part: part.over()

## A place on it, from its middle.
static func spot(x: float, z: float) -> Vector3:
	return Vector3(at.x + x, Land.height(at.x + x, at.y + z), at.y + z)

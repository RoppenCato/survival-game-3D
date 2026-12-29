extends Sheet
## Whether the beasts' legs keep pace with the ground: each kind goes straight on at the speeds it has in play, moved by the game's own code, and it is counted how many steps every paw takes against
## how many are due at that speed, how much of a round a paw stands still, how far it slides while it stands, in what order the paws land (hL 0; a walk is fL 25, hR 50, fR 75),
## and how deep the skin under a foot goes into the ground.
##   GODOT="--fixed-fps 60" W=480 H=300 sh tools/run.sh bot=gaits out=C:/folder [only=wolf,dog] [pic=1: a sheet from the side of each]

const Y := 60.0
const MID := Vector3(150, Y, 0)
const GOES := {"wolf": [0.9, 1.6, 2.6, 4.3, 7.6], "boar": [0.6, 1.4, 2.6, 5.5, 8.0], "bear": [0.8, 1.9, 2.3, 3.8, 6.0], "deer": [0.8, 1.6, 2.6, 7.5], "reindeer": [0.8, 1.6, 2.6, 6.5],
	"cow": [0.65, 1.3, 3.0], "sheep": [0.55, 1.2, 3.0], "goat": [0.6, 1.3, 3.2], "hen": [0.3, 0.7, 1.6], "dog": [0.95, 2.3, 5.2], "cat": [0.6, 2.5, 3.7]}
## How long a stride is, in metres, out of the .glb files (python tools/sculpt/tread.py game/models/wolf.glb): what is due is reckoned from it, and `reads` below has to come near.
const STRIDE := {"wolf": {"walk": 0.78, "trot": 1.38, "run": 3.13}, "boar": {"walk": 0.48, "run": 1.58, "gallop": 2.48}, "bear": {"walk": 0.84, "run": 3.02}, "deer": {"walk": 0.64, "run": 3.08},
	"reindeer": {"walk": 0.64, "run": 3.08}, "cow": {"walk": 0.78, "run": 2.36}, "sheep": {"walk": 0.45, "run": 1.40}, "goat": {"walk": 0.54, "run": 1.66}, "hen": {"walk": 0.19, "run": 0.45},
	"dog": {"walk": 0.70, "trot": 1.03, "run": 1.87}, "cat": {"walk": 0.38, "run": 1.23}}
const FEET := ["hL", "fL", "hR", "fR"]

var kind := ""
var b: Foe
var q: Pets.Pet
var v := 0.0
var z := 0.0

var _soles := {}

func fig() -> Fig: return b.fig if b else q.fig

func dress(k: String) -> void:
	kind = k
	z = 0.0
	if b: b.queue_free()
	if q: q.fig.queue_free()
	b = null
	q = null
	if k in ["dog", "cat"]:
		q = Pets.Pet.new()
		q.kind = k
		q.coat = "tabby" if k == "cat" else "grey"
		q.who = Pets.list[0].who
		q.fig = Fig.new()
		q.fig._build(Fig.src(k), ["%s_%s" % [k, q.coat]])
		(q.fig.parts["%s_%s" % [k, q.coat]] as MeshInstance3D).set_instance_shader_parameter("fur", 1.0)
		Pets.it.add_child(q.fig)
		q.x = MID.x
		q.y = Y
		q.level = Y
		q.d = 6.0
		q.does = "idle"
		return
	b = Foe.new("deer" if k == "reindeer" else k, MID.x, 0.0, {})
	main.add_child(b)
	Beasts.dress(b)
	if k == "reindeer":      # as Beasts dresses a deer in the north
		b.fig.queue_free()
		b.fig = Beasts._reindeer(b)
		b.add_child(b.fig)
	b.him = main.hero
	b.d = 6.0
	b.st = "graze"

func ahead(dt: float) -> void:
	z += v * dt
	if b:
		b._dt = dt
		b.v = v
		b.p = Vector3(MID.x, Y, z)
		b.position = b.p
		b.basis = Basis.from_euler(Vector3.ZERO).scaled(Vector3.ONE * b.size)
		b.visible = true
		b._show_beast(dt)
	else:
		q.speed = v
		q.z = z
		Pets._show(q, dt, main.hero)

func play() -> void:
	var h: Hero = main.hero
	stage(MID, 260.0)
	Paws.stage = func(_x: float, _z: float) -> float: return Y
	Sky3.to(11.0)
	main.hud.visible = false
	h.fixed = {"x": MID.x + 30.0, "y": Y, "z": MID.z, "yaw": -1.57, "clip": "idle"}
	mark = func(): return [Vector3(MID.x, Y, z), 1.57]
	ticks(2)
	for k: String in GOES:
		if not on(k): continue
		dress(k)
		var big := 0.35 if k == "cat" or k == "hen" else 0.6 if k == "dog" else maxf(0.7, float(Beasts.KIND["deer" if k == "reindeer" else k].tall))
		eye = [0.0, 6.0, 0.3 + big * 0.5, big * 0.5]
		lens = 17.0 * big / 0.9
		var st: Dictionary = Paws.of(fig()).step
		say("GAIT %s  reads %s" % [k + ", a stride:", ", ".join(["walk", "trot", "run", "gallop"].filter(func(n: String) -> bool: return st.has(n)).map(func(n: String) -> String: return "%s %.2f m" % [n, st[n].v * st[n].t]))])
		for speed: float in GOES[k]: await count(speed, st)
		if main.args.has("pic"):
			for speed: float in GOES[k]:
				v = speed
				for i in 40: ahead(S)
				await rows("%s_%d" % [k, roundi(speed * 100.0)], 6, 3, ahead)

## The skin under each foot: the points that lie furthest down, however the foot is turned, as [[bone, weight, where in that bone], ...] of each.
func soles(f: Fig) -> Dictionary:
	var S_: Fig.Src = f.S
	var o := {}
	for n: String in FEET:
		if not S_.at.has(n + "_up"): continue
		var bones := [S_.at[n + "_ft"], S_.at.get(n + "_to", -1)]
		var all := []
		for m: String in f.parts:
			if not S_.meshes.has(m) or not f.parts[m].visible: continue
			var a: Array = (S_.meshes[m] as Mesh).surface_get_arrays(0)
			var P: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var B: PackedInt32Array = a[Mesh.ARRAY_BONES]
			var W: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
			var k := B.size() / P.size()
			for i in P.size():
				var w := 0.0
				for j in k: if S_.skin.get_bind_bone(B[i * k + j]) in bones: w += W[i * k + j]
				if w > 0.7:
					var bs := []
					for j in k: if W[i * k + j] > 0.0: bs.append([S_.skin.get_bind_bone(B[i * k + j]), W[i * k + j], S_.skin.get_bind_pose(B[i * k + j]) * P[i]])
					all.append([P[i], bs])
		var far := {}
		for i in 24:
			var d := Vector3(0, -cos(PI * (i - 12) / 14.0), sin(PI * (i - 12) / 14.0))
			var best := -1e9
			var who := -1
			for j in all.size():
				var x: float = d.dot(all[j][0])
				if x > best:
					best = x
					who = j
			if who >= 0: far[who] = true
		o[n] = far.keys().map(func(j: int) -> Array: return all[j][1])
	return o

func lowest(f: Fig, so: Array) -> float:
	var least := 1e9
	for bs: Array in so:
		var p := Vector3.ZERO
		for x: Array in bs: p += (f.sk.get_bone_global_pose(x[0]) * (x[2] as Vector3)) * float(x[1])
		least = minf(least, (f.global_transform * f.sk.transform * p).y - Y)
	return least

func count(speed: float, st: Dictionary) -> void:
	v = speed
	var f := fig()
	_aim()
	for i in 60: ahead(S)
	var feet: Array = FEET.filter(func(n: String) -> bool: return f.S.at.has(n + "_up"))
	var ends: Array = feet.map(func(n: String) -> int: return f.S.at.get(n + "_to", f.S.at[n + "_ft"]))
	var was: Array = ends.map(func(_i: int) -> Vector3: return Vector3.ZERO)
	var stands: Array = feet.map(func(_n: String) -> bool: return false)
	var steps := 0
	var still := 0
	var slid := 0.0
	var downs: Array = feet.map(func(_n: String) -> Array: return [])
	const N := 360
	if not _soles.has(kind): _soles[kind] = soles(f)
	var under: Dictionary = _soles[kind]
	var deep := 0.0
	var often := 0
	var rides := PackedFloat32Array()
	for i in N + 1:
		if i % 10 == 0: _aim()
		ahead(S)
		for e in ends.size():
			var at: Vector3 = f.global_transform * f.sk.transform * f.sk.get_bone_global_pose(ends[e]).origin
			if i > 0:
				var gone := Vector2(at.x - was[e].x, at.z - was[e].z).length() / S
				var stood: bool = gone < (0.8 if stands[e] else 0.3) * v      # a hoof that rolls off slowly has not come down anew
				if stood:
					still += 1
					slid += gone * S
				var lo := lowest(f, under[feet[e]])
				deep = minf(deep, lo)
				if lo < -0.005: often += 1
				if stood: rides.append(lo)
				if stood and not stands[e]:
					steps += 1
					downs[e].append(Paws.of(f).phase)
				stands[e] = stood
				if main.args.has("log") and i < 60: print("%d %s phase %.2f  %.2f m/s  %s  %.0f mm up" % [i, feet[e], Paws.of(f).phase, gone, "stands" if stood else "", (at.y - Y) * 1000.0])
			was[e] = at
	var n := ""
	var top := 0.0
	for x in f.low.live:
		if st.has(x.clip.name) and x.w > top:
			n = x.clip.name
			top = x.w
	var size: float = b.size if b else 1.0
	var due: float = N * S * speed / (float(STRIDE[kind][n]) * size) * feet.size()
	# where each lands in a round of its own clock, after the left hind
	var order := ""
	var lands: Array = downs.map(func(l: Array) -> float:
		var c := Vector2.ZERO
		for t: float in l: c += Vector2.from_angle(TAU * t)
		return fposmod(c.angle() / TAU, 1.0))
	for e in range(1, feet.size()): order += " %s %d" % [feet[e], roundi(fposmod(lands[e] - lands[0], 1.0) * 100.0)]
	say("  %4.2f m/s %-4s steps %3d of %3d due, %4.1f rounds a second, a paw stands %2d%% and slides %3.0f mm a step;%s" % [speed, n, steps, roundi(due), due / feet.size() / (N * S), roundi(100.0 * still / (N * feet.size())), 1000.0 * slid / maxi(1, steps), order])
	rides.sort()
	say("            soles: at the deepest %3.0f mm under the ground, more than 5 mm under %2d%% of the time; one that stands is at %+3.0f mm, between %+3.0f and %+3.0f" % [-1000.0 * deep, roundi(100.0 * often / (N * feet.size())),
		1000.0 * rides[rides.size() / 2] if rides else 0.0, 1000.0 * rides[rides.size() / 20] if rides else 0.0, 1000.0 * rides[rides.size() * 19 / 20] if rides else 0.0])

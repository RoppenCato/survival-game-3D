extends Sheet
## Whether the beasts' legs keep pace with the ground: each kind goes straight on at the speeds it has in play, moved by the game's own code, and it is counted how many steps every paw takes against
## how many are due at that speed, how much of a round a paw stands still, how far it slides while it stands, and in what order the paws land (hL 0; a walk is fL 25, hR 50, fR 75).
##   GODOT="--fixed-fps 60" W=480 H=300 sh tools/run.sh bot=gaits out=C:/folder [only=wolf,dog] [pic=1: a sheet from the side of each]

const Y := 60.0
const MID := Vector3(150, Y, 0)
const GOES := {"wolf": [0.9, 1.6, 2.6, 4.3, 7.6], "boar": [0.6, 1.4, 2.6, 5.5], "bear": [0.8, 1.9, 2.3, 3.8, 6.0], "deer": [0.8, 1.6, 2.6, 7.5], "reindeer": [0.8, 1.6, 2.6, 6.5],
	"cow": [0.65, 1.3, 3.0], "sheep": [0.55, 1.2, 3.0], "goat": [0.6, 1.3, 3.2], "hen": [0.3, 0.7, 1.6], "dog": [0.95, 2.3, 5.2], "cat": [0.6, 2.5, 3.7]}
## The speeds the movements are made for, out of the .glb files (python tools/sculpt/tread.py game/models/wolf.glb): what `reads` below has to come near.
const MADE := {"wolf": [0.90, 7.30, 2.44], "boar": [0.60, 3.89], "bear": [0.79, 5.31], "deer": [0.81, 7.67], "reindeer": [0.81, 7.67], "cow": [0.65, 4.68], "sheep": [0.57, 3.62], "goat": [0.62, 4.31],
	"hen": [0.32, 1.35], "dog": [0.95, 5.0, 2.2], "cat": [0.60, 1.85]}
const FEET := ["hL", "fL", "hR", "fR"]

var kind := ""
var b: Foe
var q: Pets.Pet
var v := 0.0
var z := 0.0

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
		say("GAIT %s  reads %s" % [k, ", ".join(["walk", "trot", "run"].filter(func(n: String) -> bool: return st.has(n)).map(func(n: String) -> String: return "%s %.2f" % [n, st[n].v]))])
		for speed: float in GOES[k]: await count(speed, st)
		if main.args.has("pic"):
			for speed: float in GOES[k]:
				v = speed
				for i in 40: ahead(S)
				await rows("%s_%d" % [k, roundi(speed * 100.0)], 6, 3, ahead)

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
	var due: float = N * S * speed / (float(MADE[kind][{"walk": 0, "run": 1, "trot": 2}[n]]) * size * float(st[n].t)) * feet.size()
	# where each lands in a round of its own clock, after the left hind
	var order := ""
	var lands: Array = downs.map(func(l: Array) -> float:
		var c := Vector2.ZERO
		for t: float in l: c += Vector2.from_angle(TAU * t)
		return fposmod(c.angle() / TAU, 1.0))
	for e in range(1, feet.size()): order += " %s %d" % [feet[e], roundi(fposmod(lands[e] - lands[0], 1.0) * 100.0)]
	say("  %4.2f m/s %-4s steps %3d of %3d due, %4.1f rounds a second, a paw stands %2d%% and slides %3.0f mm a step;%s" % [speed, n, steps, roundi(due), due / feet.size() / (N * S), roundi(100.0 * still / (N * feet.size())), 1000.0 * slid / maxi(1, steps), order])

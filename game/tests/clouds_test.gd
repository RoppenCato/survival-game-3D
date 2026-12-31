extends Bot
## Whether the clouds keep still, glide and go with one wind (Robin, 2026-12-31: "The clouds are flickering and moving weirdly"). Nobody sees a film here, so every frame is held against others:
##   glide   the eye stands still. No spot of the sky (8 by 8 points) may leap more from one frame to the next than it does in those beside it, and no frame in four may be another than the rest: the front of a cover
##           stood still for three and leapt in the fourth
##   turn    nothing goes on but the eye: it turns, looks up, or runs 100 m. The middle of each cloud must stay in its direction of the sky, and no cloud may roll so much round it that one sees it: clouds hung up by the
##           eye's own way slid over the sky at every turn of his head. (A little they give, or they would lean and be drawn out at the sides of the picture: cloud.gdshader)
##   wind    each cloud is followed for some seconds, over uneven frames: all go one way, at the wind's speed
##   W=860 H=360 T=170 sh tools/run.sh bot=clouds_test most=160 [only=glide,turn,wind,day or single ones by name] [out=C:/folder: the two frames of every leap; raw=1 as well: every frame, for tools of one's own]

const GLIDE := {      # hour, weather, day, season, seconds, frames a second; then the weather that comes and how long before
	"fair": [13.0, "clear", 1, "summer", 6.0, 60.0], "many": [13.0, "clear", 2, "summer", 6.0, 60.0], "evening": [19.9, "clear", 2, "summer", 4.0, 60.0], "night": [0.5, "clear", 5, "summer", 4.0, 60.0],
	"overcast": [13.0, "overcast", 3, "autumn", 6.0, 60.0], "storm": [13.0, "storm", 1, "summer", 4.0, 60.0], "snow": [11.0, "snow", 3, "winter", 4.0, 60.0],
	"comes": [13.0, "clear", 3, "autumn", 18.0, 30.0, "overcast", 70.0], "goes": [13.0, "overcast", 3, "autumn", 18.0, 30.0, "clear", 70.0], "stormy": [16.0, "clear", 5, "autumn", 12.0, 30.0, "storm", 58.0],
	"shower": [14.0, "clear", 1, "summer", 12.0, 30.0, "shower", 66.0], "old": [13.0, "overcast", 3, "autumn", 4.0, 60.0]}
const TURN := {      # the same, then degrees a second round, degrees a second up, metres a second; and how much of what is drawn on the sky may be elsewhere in the end. The picture's own points fall otherwise each time, which alone makes 0.15 to 0.23.
	# (The clouds of before 2026-12-31 came to 1.01, 0.69 and 0.47; nailed fast, leaning at the sides, to 0.21, 0.23 and 0.17; as they are now to 0.58 to 0.68, by which clouds stand there, 0.46 and 0.22; laid quite level and never drawn out to 0.79, 0.53 and 0.31)
	"turns": [13.0, "overcast", 3, "autumn", 24.0, 0.0, 0.0, 0.74], "turns_fair": [13.0, "clear", 2, "summer", 24.0, 0.0, 0.0, 0.52], "looks_up": [13.0, "clear", 2, "summer", 0.0, 7.0, 0.0, 0.30], "runs": [13.0, "overcast", 3, "autumn", 0.0, 0.0, 40.0, 0.05]}
const LEAP := 1.6      ## of 255, the most a spot may leap
const STRAY := 0.02     ## degrees a cloud's middle may move on the sky for each degree he turns
const ROLL := 0.15      ## degrees it may roll round it, all of them taken together

var eye := Vector3(-252.0, 40.0, 12.0)
var yaw := 0.0
var pitch := 0.0
var raw: FileAccess
var frames := []

func play() -> void:
	Play.chapter_one()
	await tp(62.0, 4.0, 62.0, 14.0)
	h().visible = false
	UI.it.hud.visible = false
	main.free_eye = true
	for c in main.get_children(): if c is Node3D and not c in [main.sky, main.cam, main.hero]: c.visible = false
	for c in [main.sky.weather, main.sky.life, main.sky.wild]: c.visible = false      # rain, birds and seeds are never twice the same
	var only: PackedStringArray = (main.args.get("only", "glide,turn,wind,day") as String).split(",")
	want(not main.sky.clouds.get_child(0).is_physics_interpolated_and_enabled(), "the engine does not put them between two places of its own")
	for k: String in GLIDE: if "glide" in only or k in only: await _glide(k, GLIDE[k])
	for k: String in TURN: if "turn" in only or k in only: await _turn(k, TURN[k])
	if "wind" in only: await _wind()
	if "day" in only: await _glide("day", [6.0, "clear", 1, "summer", 70.0, 30.0])

func _eye() -> void:
	main.cam.global_transform = Transform3D(Basis.from_euler(Vector3(pitch, yaw + PI, 0)), eye)
	main.light_up()

func _begin(q: Array) -> void:
	Play.S.season = q[3]
	Sky3.set_season(q[3], true)
	Sky3.set_kind(q[1])
	for i in 2:
		Play.S.day.t = q[0]
		Play.S.day.n = q[2]
		Sky3.to(q[0], q[2])
		if i == 0: for j in 400: Sky3.tick(0.1)
	eye = Vector3(-252.0, 40.0, 12.0)
	yaw = -1.2
	pitch = 0.40

func _shot(name_: String) -> Image:
	_eye()
	await RenderingServer.frame_post_draw
	var m := get_viewport().get_texture().get_image()
	if main.args.has("raw"):
		m.convert(Image.FORMAT_RGB8)
		if frames.is_empty(): raw = FileAccess.open("%s/%s.raw" % [out, name_], FileAccess.WRITE)
		raw.store_buffer(m.get_data())
		var b: Basis = main.cam.global_basis
		frames.append([m.get_width(), m.get_height(), b.x.x, b.x.y, b.x.z, b.y.x, b.y.y, b.y.z, b.z.x, b.z.y, b.z.z, main.cam.fov])
	m.convert(Image.FORMAT_L8)
	return m

func _shut(name_: String) -> void:
	if frames: FileAccess.open("%s/%s.json" % [out, name_], FileAccess.WRITE).store_string(JSON.stringify(frames))
	frames = []
	raw = null

# ---- the eye stands still

func _glide(name_: String, q: Array) -> void:
	_begin(q)
	if name_ == "old":      # as after some hours of play: the numbers that only grow
		Sky3.time += 10000.0
		Clouds.dr += 200.0
	if q.size() > 6:
		Weather.kind = q[6]
		for i in int(q[7] * 30.0): Sky3.tick(1.0 / 30.0)
	var spots := PackedFloat32Array()
	var all := PackedFloat32Array()
	var last: Image
	var whole: Image
	for i in 6 + int(q[4] * q[5]):
		Weather._bolt_at = 1e9      # no lightning
		main.step(1.0 / q[5])
		var m := await _shot(name_)
		if i < 6: continue
		var full := m.duplicate() as Image
		for j in 3: m.shrink_x2()
		if last:
			var d := m.compute_image_metrics(last, true)
			spots.append(d.max)
			all.append(d.mean)
			if out and spots.size() > 5 and d.max > spots[-2] + LEAP:
				whole.save_png("%s/%s_%d_a.png" % [out, name_, spots.size() - 1])
				full.save_png("%s/%s_%d_b.png" % [out, name_, spots.size() - 1])
		last = m
		whole = full
	_shut(name_)
	var leap := _leap(spots)
	var beat := 0.0      # one frame in four that changes more than the others
	var mean := 0.0
	for i in all.size(): mean += all[i] / all.size()
	for k in 4:
		var s := 0.0
		var n := 0
		for i in range(k, all.size(), 4):
			s += all[i]
			n += 1
		beat = maxf(beat, s / n - mean)
	say("%-10s a frame changes %.3f, one in four %.3f more; the worst spot in the middle %.1f, at most %.1f" % [name_, mean, beat, _middle(spots), Array(spots).max()])
	want(leap[0] <= LEAP and beat < 0.03 + 0.15 * mean, "%s: it glides (the worst leap %.1f, at frame %d)" % [name_, leap[0], leap[1]])

func _middle(d: PackedFloat32Array) -> float:
	var l := d.duplicate()
	l.sort()
	return l[l.size() / 2]

## By how much a frame stands out from the eight round it.
func _leap(d: PackedFloat32Array) -> Array:
	var most := [0.0, 0]
	for i in range(4, d.size() - 4):
		var by := _middle(d.slice(i - 4, i + 5))
		if d[i] - by > most[0]: most = [d[i] - by, i]
	return most

# ---- only the eye moves

const STEP := 1.2
const UP := 34
const ROUND := 300

## How light it is in each direction of the sky, from three degrees up; -1 where he does not look. Then what matters: how much lighter a spot is than the next one, so that the glow round the sun, which goes with the lens, is out of it.
func _sky(m: Image) -> PackedFloat32Array:
	var o := PackedFloat32Array()
	o.resize(UP * ROUND)
	o.fill(-1.0)
	var w := m.get_width()
	var hi := m.get_height()
	var by := m.get_data()
	var b: Basis = main.cam.global_basis.inverse()
	var f := 1.0 / tan(deg_to_rad(main.cam.fov) / 2.0)
	for e in UP:
		var el := deg_to_rad(3.0 + e * STEP)
		for a in ROUND:
			var az := deg_to_rad(a * STEP)
			var v := b * Vector3(cos(el) * sin(az), sin(el), cos(el) * cos(az))
			if v.z > -0.3: continue
			var x := (v.x / -v.z * f * hi / w * 0.5 + 0.5) * w - 0.5
			var y := (0.5 - v.y / -v.z * f * 0.5) * hi - 0.5
			if x < 8.0 or y < 8.0 or x > w - 9.0 or y > hi - 9.0: continue
			var i := int(y) * w + int(x)
			var u := x - int(x)
			o[e * ROUND + a] = lerpf(lerpf(by[i], by[i + 1], u), lerpf(by[i + w], by[i + w + 1], u), y - int(y))
	var d := PackedFloat32Array()
	d.resize(UP * ROUND)
	d.fill(1e6)
	for e in UP - 1:
		for a in ROUND:
			var i := e * ROUND + a
			var r := e * ROUND + (a + 1) % ROUND
			if o[i] >= 0.0 and o[r] >= 0.0 and o[i + ROUND] >= 0.0: d[i] = 2.0 * o[i] - o[r] - o[i + ROUND]
	return d

func _turn(name_: String, q: Array) -> void:
	_begin(q)
	pitch = 0.30
	for i in 6:
		main.step(1.0 / 60.0)
		await _shot(name_)
	frames = []
	var first := PackedFloat32Array()
	var drawn := 0.0
	var off := 0.0
	var many := 0
	var was: Image
	var way: Basis
	var form := Vector3.ZERO      # how far their middles went, how much they rolled, how many looks
	var by := deg_to_rad(absf(q[4]) + absf(q[5])) * 0.1
	var apart := maxi(1, ceili(deg_to_rad(2.4) / maxf(by, 0.001)))      # the two pictures held against each other: some 2.4 degrees apart, or the picture's own grain is more than what is looked for
	for i in 26:
		main.step(0.0)
		var m := await _shot(name_)
		if was and by > 0.0 and i % apart == 0:
			for l in Clouds.it.list: if l.k == Clouds.FAIR or l.k == Clouds.ROLL: form += _follow(l.leaves[0], was, way, m)
		if i % apart == 0:
			was = m.duplicate()
			way = main.cam.global_basis
		m.shrink_x2()
		var d := _sky(m)
		if first.is_empty(): first = d
		else:
			for j in d.size():
				if d[j] > 1e5: continue
				if first[j] > 1e5: first[j] = d[j]
				else:
					drawn += absf(first[j])
					off += absf(d[j] - first[j])
					many += 1
		yaw += deg_to_rad(q[4]) * 0.1
		pitch += deg_to_rad(q[5]) * 0.1
		eye.x += q[6] * 0.1
	_shut(name_)
	say("%-10s of %.2f drawn at a spot of the sky %.2f is elsewhere when he has moved (%d looks)" % [name_, drawn / many, off / many, many])
	want(off < drawn * q[7], "%s: the clouds stay where they are (%.0f of a hundred slid)" % [name_, 100.0 * off / drawn])
	if form.z > 0.0:
		form /= Vector3(form.z * by * apart, form.z * by * apart, 1.0)
		want(form.z > 20.0 and form.x < STRAY and form.y < ROLL, "%s: for each degree a cloud's middle goes %.3f and it rolls %.3f (%d looks)" % [name_, form.x, form.y, form.z])

const GRID := Vector2i(24, 14)

## How far a cloud's middle has gone on the sky from one picture to the next, and how much it has rolled round it, in radians; (0, 0, 0) where it cannot be seen well enough. The small patch of sky round it is laid over the next picture and
## pushed and turned until it fits best (least squares on how light each spot is).
func _follow(leaf: Clouds.Leaf, was: Image, way: Basis, m: Image) -> Vector3:
	var v := leaf.v
	if v[3] < 0.6 or leaf.at != Clouds.it._stamp: return Vector3.ZERO
	var c := Vector3(v[0], v[1], v[2])
	var f := c.normalized()
	var u := f.cross(Vector3.UP).normalized().cross(f)
	var mid := (c + u * v[5] * 0.42).normalized()
	var r := mid.cross(Vector3.UP).normalized()
	u = r.cross(mid)
	var a := clampf(v[4] / c.length(), 0.03, 0.25)
	var b := clampf(v[5] / c.length() * 0.7, 0.025, 0.2)
	var p := _patch(was, way, mid, r, u, a, b, Vector3.ZERO)
	if p.is_empty(): return Vector3.ZERO
	var at := Vector3.ZERO      # so far to the right, up, and round
	var rest := 0.0
	var wide := 0.0
	for x in p: wide += x * x
	if wide < 16.0 * p.size(): return Vector3.ZERO
	for turn in 8:
		var o := _patch(m, main.cam.global_basis, mid, r, u, a, b, at)
		if o.is_empty(): return Vector3.ZERO
		var A := Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO)
		var e := Vector3.ZERO
		rest = 0.0
		for y in range(1, GRID.y - 1):
			for x in range(1, GRID.x - 1):
				var i := y * GRID.x + x
				var gx := (o[i + 1] - o[i - 1]) * (GRID.x - 1) / (4.0 * a)
				var gy := (o[i + GRID.x] - o[i - GRID.x]) * (GRID.y - 1) / (4.0 * b)
				var X := (2.0 * x / (GRID.x - 1) - 1.0) * a
				var Y := (2.0 * y / (GRID.y - 1) - 1.0) * b
				var g := Vector3(gx, gy, gy * X - gx * Y)
				var d := p[i] - o[i]
				rest += d * d
				A.x += g * g.x
				A.y += g * g.y
				A.z += g * g.z
				e += g * d
		if absf(A.determinant()) < 1e-3: return Vector3.ZERO
		at += A.inverse() * e
	if rest > wide * 0.10 or absf(at.z) > 0.2: return Vector3.ZERO      # something else is before it
	return Vector3(Vector2(at.x, at.y).length(), absf(at.z), 1.0)

func _patch(m: Image, way: Basis, mid: Vector3, r: Vector3, u: Vector3, a: float, b: float, at: Vector3) -> PackedFloat32Array:
	var o := PackedFloat32Array()
	var w := m.get_width()
	var hi := m.get_height()
	var by := m.get_data()
	var f := 1.0 / tan(deg_to_rad(main.cam.fov) / 2.0)
	var back := way.inverse()
	var sum := 0.0
	for j in GRID.y:
		for i in GRID.x:
			var q := Vector2((2.0 * i / (GRID.x - 1) - 1.0) * a, (2.0 * j / (GRID.y - 1) - 1.0) * b).rotated(at.z) + Vector2(at.x, at.y)
			var v := back * (mid + r * q.x + u * q.y)
			if v.z > -0.2: return PackedFloat32Array()
			var x := (v.x / -v.z * f * hi / w * 0.5 + 0.5) * w - 0.5
			var y := (0.5 - v.y / -v.z * f * 0.5) * hi - 0.5
			if x < 1.0 or y < 1.0 or x > w - 3.0 or y > hi - 3.0: return PackedFloat32Array()
			var k := int(y) * w + int(x)
			var t := x - int(x)
			o.append(lerpf(lerpf(by[k], by[k + 1], t), lerpf(by[k + w], by[k + w + 1], t), y - int(y)))
			sum += o[-1]
	for i in o.size(): o[i] -= sum / o.size()
	return o

# ---- the wind has them all

func _wind() -> void:
	for q in [["fair", 13.0, "clear", 2, "summer"], ["overcast", 13.0, "overcast", 3, "autumn"], ["the front of a storm", 13.0, "clear", 3, "autumn", "storm", 62.0]]:
		_begin(q.slice(1))
		if q.size() > 5:
			Weather.kind = q[5]
			for i in int(q[6] * 30.0): Sky3.tick(1.0 / 30.0)
		var was := {}
		var secs := 0.0
		var blown := 0.0
		var worst := 0.0
		var step_ := 0.0
		var hit := 0
		var c := Clouds.it
		for i in 400:
			var dt: float = [0.008, 0.030, 0.011, 0.008, 0.024, 0.008][i % 6]
			main.step(dt)
			secs += dt
			var at := {}
			var go: Vector2 = c.cloud_mat.get_shader_parameter("uGo")
			for l in c.list:
				var v: PackedFloat32Array = l.leaves[0].v
				if l.k == Clouds.BANK or l.leaves[0].at != c._stamp: continue
				at[l] = Vector2(v[0], v[2]) + go      # where the card's shader puts it in this frame
				if was.has(l) and (at[l] - was[l]).length() < 100.0:
					var d: Vector2 = (at[l] - was[l]) / dt
					worst = maxf(worst, absf(rad_to_deg(d.angle_to(Clouds.WD))))
					step_ = maxf(step_, d.length())
					blown += d.length()
					hit += 1
			was = at
		say("%s: %d clouds over %.1f s, %.2f m a second, never more than %.2f, never more than %.2f degrees off the wind" % [q[0], was.size(), secs, blown / hit, step_, worst])
		want(worst < 1.5 and step_ < blown / hit * 1.35 and blown / hit < 12.0, "%s: one wind has them all" % q[0])

extends "res://tests/cave_beasts.gd"
## Whether the cave's spiders live their own lives or run on a word of command (Robin, 2026-12-29: "Spiders seem to mostly run when crawling in the spaces, it looks a bit artifical ... (like its programmed).
## It should be more "lively" and random"). He crawls with his torch through every tight place, now and then stopping to look, and all that has legs within six metres of him is watched:
##   GODOT="--fixed-fps 60" T=170 sh tools/run.sh bot=cave_lively out=C:/folder [only=count,strip,twice,cost] [at=3]
## count: how many move at a time, how many set off in the same half second, how fast, whither. strip: sheets of moments of one tight place. twice: the same place met twice.

const KINDS := ["spider", "centipede"]
var _was := {}
var _moving := {}
var _begun := []               ## when each set off, how far off he was, whether away from him
var _speeds := []
var _away_ := 0
var _to := 0
var _shares := []
var _counts := []
var _most := 0
var _about := {}               ## how many were about him, by the frame

func play() -> void:
	await tp(Cave.MOUTH.out.x, Cave.MOUTH.out.z)
	await secs(1.0)
	Cave.enter()
	await secs(2.0)
	Play.S.torch_on = true
	Play.wear()
	seed(int(main.args.get("seed", "7")))
	var only: PackedStringArray = (main.args.get("only", "count") as String).split(",", false)
	if "count" in only: await _count()
	if "strip" in only: await _strip(int(main.args.get("at", "0")))

func _hold() -> void:
	Play.S.hp = 100.0
	for b: Foe in Beasts.list: b.held = true

## The parts of the way where he must go bent, and a metre before each: [[from, to], ...] in metres along it.
func _tight() -> Array:
	var P: Array = Cave.it.small.plain.path
	var L := []
	var from := -1.0
	var s := 0.0
	for i in range(2, P.size()):
		var a := Vector2(P[i - 1][0], P[i - 1][1])
		var b := Vector2(P[i][0], P[i][1])
		var l := a.distance_to(b)
		var t := 0.0
		while t < l:
			var q := a.lerp(b, t / l)
			var low := Cave.low(Vector3(Cave.AT.x + q.x, 0, Cave.AT.z + q.y), atan2(b.x - a.x, b.y - a.y))
			if low and from < 0.0: from = s + t
			if not low and from >= 0.0:
				if s + t - from > 1.5:
					if L and from - L[-1][1] < 4.0: L[-1][1] = s + t
					else: L.append([from, s + t])
				from = -1.0
			t += 0.25
		s += l
	return L

func _on_way(s: float) -> Array:
	var P: Array = Cave.it.small.plain.path
	for i in range(2, P.size()):
		var a := Vector2(P[i - 1][0], P[i - 1][1])
		var b := Vector2(P[i][0], P[i][1])
		var l := a.distance_to(b)
		if s <= l or i == P.size() - 1: return [a.lerp(b, clampf(s / l, 0.0, 1.0)), atan2(b.x - a.x, b.y - a.y)]
		s -= l
	return []

func _put_him(s: float) -> void:
	var q := _on_way(s)
	h().p = Vector3(Cave.AT.x + q[0].x, Cave.height(Cave.AT.x + q[0].x, Cave.AT.z + q[0].y), Cave.AT.z + q[0].y)
	h().yaw = lerp_angle(h().yaw, q[1], 0.12)
	main.view.yaw = h().yaw
	_hold()

func _see(t: float, dt: float) -> void:
	var v: CaveVermin = Cave.it.small.vermin
	var him: Vector3 = h().p - Cave.AT + Vector3(0, 0.8, 0)
	var n := 0
	var m := 0
	for k: String in KINDS:
		var M: MultiMesh = v._mm[k]
		for i in M.instance_count:
			var id := k + str(i)
			var p := M.get_instance_transform(i).origin
			if p.y < -29.0 and absf(p.x) < 0.01 or p.distance_to(him) > 6.0:
				_was.erase(id)
				_moving.erase(id)
				continue
			n += 1
			if not _was.has(id):
				_was[id] = p
				continue
			var s: float = p.distance_to(_was[id]) / dt
			if s > 0.015 and s < 4.0:
				m += 1
				_speeds.append(s)
				if not _moving.get(id, 0.0) > 0.0:
					_begun.append([t, p.distance_to(him), id])
				_moving[id] = 0.35
				if (p - _was[id]).dot(p - him) > 0.0: _away_ += 1
				else: _to += 1
			else: _moving[id] = _moving.get(id, 0.0) - dt
			_was[id] = p
	_counts.append(n)
	_about[roundi(t * 60.0)] = n
	if n >= 3: _shares.append(float(m) / n)
	_most = maxi(_most, m)

func _count() -> void:
	var T := _tight()
	say("  he goes bent in %d places: %s" % [T.size(), T.map(func(q): return "%.0f-%.0f m" % q)])
	var t := 0.0
	var dt := 1.0 / 60.0
	for q: Array in T:
		var s: float = maxf(4.0, q[0] - 6.0)
		_was = {}
		_moving = {}
		Cave.it.small.vermin.quiet()
		for i in 180:      # they were there before him
			_put_him(s)
			main.step(dt)
		var stop: float = (q[0] + q[1]) / 2.0
		var still := 0.0
		while s < q[1] + 3.0:
			if s > stop and still < 8.0: still += dt
			else: s += 1.7 * dt
			_put_him(s)
			main.step(dt)
			t += dt
			_n += 1
			_see(t, dt)
			if _n % 30 == 0: await get_tree().process_frame
		t += 100.0
	_tell(t)

func _tell(_t: float) -> void:
	_speeds.sort()
	_shares.sort()
	var pick := func(L: Array, u: float) -> float: return L[int((L.size() - 1) * u)] if L else 0.0
	say("  within six metres: %.1f on the whole, %d at the most" % [_counts.reduce(func(a, b): return a + b, 0) / float(maxi(1, _counts.size())), _counts.max()])
	say("  of three or more there, so many move at a time: half the time under %.0f%%, a tenth of the time over %.0f%%, at the most %.0f%% (%d of them)" % [100.0 * pick.call(_shares, 0.5), 100.0 * pick.call(_shares, 0.9), 100.0 * pick.call(_shares, 1.0), _most])
	var L := _begun.map(func(q): return q[0])
	var most := 0
	var three := 0
	var i := 0
	while i < L.size():
		var j := i
		while j < L.size() and L[j] - L[i] < 0.5: j += 1
		most = maxi(most, j - i)
		if j - i >= 3:
			three += 1
			i = j
		else: i += 1
	say("  set off: %d times; three or more within half a second %d times, at the most %d" % [L.size(), three, most])
	# of those about him when it happens, the greatest part that sets off in one half second (three or more there)
	var share := 0.0
	for a in _begun.size():
		var who := {}
		for b in range(a, _begun.size()):
			if _begun[b][0] - _begun[a][0] > 0.5: break
			who[_begun[b][2]] = true
		var there: int = _about.get(roundi(_begun[a][0] * 60.0), 0)
		if there >= 3: share = maxf(share, float(who.size()) / there)
	say("  the greatest part of those about him that sets off in one half second: %.0f%%" % (100.0 * share))
	var D := _begun.map(func(q): return q[1])
	D.sort()
	say("  he was so far off when they set off: %.1f, %.1f, %.1f, %.1f, %.1f m (a tenth, a quarter, half, three quarters, nine tenths)" % [pick.call(D, 0.1), pick.call(D, 0.25), pick.call(D, 0.5), pick.call(D, 0.75), pick.call(D, 0.9)])
	say("  how fast: %.2f, %.2f, %.2f, %.2f, %.2f m/s (the same parts)" % [pick.call(_speeds, 0.1), pick.call(_speeds, 0.25), pick.call(_speeds, 0.5), pick.call(_speeds, 0.75), pick.call(_speeds, 0.9)])
	say("  away from him %.0f%% of the time they move" % (100.0 * _away_ / maxf(1.0, _away_ + _to)))

## Sheets of one tight place as he crawls through it: 12 moments of the whole picture, half a second apart.
func _strip(which: int) -> void:
	var T := _tight()
	var q: Array = T[which % T.size()]
	var s: float = maxf(4.0, q[0] - 3.0)
	Cave.it.small.vermin.quiet()
	h().yaw = _on_way(s)[1]
	var L: Array[Image] = []
	var dt := 1.0 / 60.0
	var every := float(main.args.get("every", "0.5"))
	var t := 0.0
	while L.size() < 12 and s < q[1] + 4.0:
		if not main.args.has("still") or s < (q[0] + q[1]) / 2.0: s += 1.7 * dt
		_put_him(s)
		main.step(dt)
		t += dt
		_n += 1
		if t >= every:
			t = 0.0
			for i in 2: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			L.append(get_viewport().get_texture().get_image())
	var w := L[0].get_width()
	var hh := L[0].get_height()
	var sheet := Image.create(w * 3, hh * ceili(L.size() / 3.0), false, L[0].get_format())
	for i in L.size(): sheet.blit_rect(L[i], Rect2i(0, 0, w, hh), Vector2i(i % 3 * w, i / 3 * hh))
	sheet.save_jpg("%s/strip_%d.jpg" % [out, which], 0.9)
	say("  strip_%d.jpg: %.0f to %.0f m along the way" % [which, q[0], q[1]])

extends Bot
## Building in real time with the keyboard's and the mouse's own events, as at the game itself, and every slow frame told:   W=3440 H=1440 T=170 sh tools/run.sh ground=build bot=yard_hands most=150 out=C:/folder
## He walks, looks about, lays a floor and walls with the button held, goes in through his door, up a stair, raises a floor on posts, takes a piece by its points, undoes and goes on.

var t_was := 0
var worst := 0.0
var slow := 0
var frames := 0
var in_all := 0.0
var pipes := 0

func play() -> void:
	main.by_hand = false
	t_was = Time.get_ticks_usec()
	get_tree().process_frame.connect(_frame)
	await wait(1.0)
	told_frames("begun")
	var o := Grounds.at
	want(main.hands.build and Builder.k == "floor", "the mallet in his hand")
	# a row of floors with the button held, as he turns his head and walks
	await see(at(0.0, 29.0))
	hold(MOUSE_BUTTON_LEFT, true)
	await wait(0.4)
	say("held on one place: %s, he looks at %.2f %.2f" % [Build.parts.map(func(p: Build.Piece) -> Vector3: return (p.at - at(0, 0)).snapped(Vector3.ONE * 0.1)), Builder.sight.x - o.x, Builder.sight.z - o.y])
	for x in [2.0, 4.0]:
		await see(at(x, 29.0))
		say("then: %s, he looks at %.2f %.2f" % [Build.parts.map(func(p: Build.Piece) -> Vector3: return (p.at - at(0, 0)).snapped(Vector3.ONE * 0.1)), Builder.sight.x - o.x, Builder.sight.z - o.y])
	hold(MOUSE_BUTTON_LEFT, false)
	var n := Build.parts.size()
	want(n == 3, "three floors with the button held: %d" % n)
	if n == 0: return
	for x in [4.0, 2.0, 0.0]:
		await see(Build.parts[0].X * Vector3(x, -0.05, -2.0))
		await press()
	want(Build.parts.size() == 6, "and the row behind: %d" % Build.parts.size())
	told_frames("six floors")
	var f: Build.Piece = Build.parts[0]
	# the second on the belt is the wall
	await tap_key(KEY_2)
	want(Builder.k == "wall", "2 takes the wall: %s" % Builder.k)
	await see(f.X * Vector3(0.0, 0.05, -3.0))
	hold(MOUSE_BUTTON_LEFT, true)
	await wait(0.3)
	for x in [1.0, 2.0, 3.0, 4.0]: await see(f.X * Vector3(x, 0.05, -3.0))
	hold(MOUSE_BUTTON_LEFT, false)
	want(count("wall") == 3, "a row of three walls: %d" % count("wall"))
	for q in [[-1.0, 0.0], [-1.0, -2.0], [5.0, 0.0], [5.0, -2.0]]:
		await see(f.X * Vector3(q[0], 0.1, q[1]))
		await press()
	want(count("wall") == 7, "the sides too: %d" % count("wall"))
	told_frames("seven walls")
	await tap_key(KEY_3)
	await see(f.X * Vector3(2.0, 0.05, 1.0))
	await press()
	want(count("door") == 1, "a door: %s, %s" % [Builder.k, Builder.why])
	await tap_key(KEY_2)
	for x in [0.0, 4.0]:
		await see(f.X * Vector3(x, 0.05, 1.0))
		await press()
	await wait(0.3)
	await pic("walls")
	# the roof, from where he stands and from the other side
	await tap_key(KEY_5)
	want(Builder.k == "roof", "5 is the roof: %s" % Builder.k)
	for x in [0.0, 2.0, 4.0]:
		await see(f.X * Vector3(x, 2.9, 1.0))
		await press()
	await walk(f.X * Vector3(9.0, 0.0, 0.0))
	await walk(f.X * Vector3(6.0, 0.0, -9.0))
	for x in [4.0, 2.0, 0.0]:
		await see(f.X * Vector3(x, 2.9, -3.0))
		await press()
	say("the roof: %d" % count("roof"))
	told_frames("the roof")
	await walk(f.X * Vector3(9.0, 0.0, -2.0))
	await walk(f.X * Vector3(8.0, 0.0, 8.0))
	await pic("house")
	# in through the door with the mallet away
	await tap_key(KEY_F)
	await walk(f.X * Vector3(2.0, 0.0, 2.4))
	await see(f.X * Vector3(2.0, 1.0, 1.0))
	await tap_key(KEY_E)
	await wait(0.9)
	await walk(f.X * Vector3(2.0, 0.0, -1.0))
	var l: Vector3 = f.inv * h().p
	want(l.z < 0.4 and l.y > -0.1, "he is in his house: %s" % l)
	await pic("inside_real")
	told_frames("in the house")
	# Q must not make him dodge, and the wheel with Ctrl held raises
	await tap_key(KEY_F)
	await see(f.X * Vector3(3.0, 0.0, -2.0))
	await tap_key(KEY_Q)
	await wait(0.2)
	want(Points.pick >= 0 and h().one.is_empty(), "Q takes the piece by a point, and he stands still: %d" % Points.pick)
	await tap_key(KEY_R)
	var m := Build.parts.size()
	for i in 3: await tap_key(KEY_Z)
	want(Build.parts.size() == m - 3, "Z three times: %d fewer" % (m - Build.parts.size()))
	told_frames("undone")
	get_tree().process_frame.disconnect(_frame)
	say("in all %.0f frames a second, %d frames over 16 ms" % [frames / maxf(0.001, in_all), slow])

func _frame() -> void:
	var u := Time.get_ticks_usec()
	var ms := (u - t_was) / 1000.0
	t_was = u
	in_all += ms / 1000.0
	frames += 1
	secs_played += ms / 1000.0
	if ms > 16.0: slow += 1
	var made := 0
	for m in [Performance.PIPELINE_COMPILATIONS_CANVAS, Performance.PIPELINE_COMPILATIONS_MESH, Performance.PIPELINE_COMPILATIONS_SURFACE, Performance.PIPELINE_COMPILATIONS_DRAW, Performance.PIPELINE_COMPILATIONS_SPECIALIZATION]: made += int(Performance.get_monitor(m))
	if ms > 40.0: say("   %.0f ms, holding %s, %d pieces, %d pipelines made, own code %.1f ms" % [ms, Builder.k, Build.parts.size(), made - pipes, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0])
	pipes = made
	worst = maxf(worst, ms)

func told_frames(what: String) -> void:
	say("%-14s worst frame %.1f ms, the picture's own pace %.0f a second" % [what, worst, frames / maxf(0.001, in_all)])
	worst = 0.0

func at(x: float, z: float) -> Vector3: return Grounds.spot(x, z)
func count(k: String) -> int: return Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == k).size()
func wait(s: float) -> void: await get_tree().create_timer(s).timeout

func hold(b: int, on: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = on
	Input.parse_input_event(e)

func press() -> void:
	await wait(0.12)
	hold(MOUSE_BUTTON_LEFT, true)
	await wait(0.05)
	hold(MOUSE_BUTTON_LEFT, false)
	await wait(0.12)

func key_event(c: int, on: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = c
	e.keycode = c
	e.pressed = on
	Input.parse_input_event(e)

func tap_key(c: int) -> void:
	key_event(c, true)
	await wait(0.05)
	key_event(c, false)
	await wait(0.10)

## The mouse is moved until he looks there.
var per := 0.0

func see(to: Vector3) -> void:
	for i in 60:
		var c: Vector3 = main.cam.global_position
		var d: Vector3 = -main.cam.global_basis.z
		var w := (to - c).normalized()
		var dy := wrapf(atan2(w.x, w.z) - atan2(d.x, d.z), -PI, PI)
		var dp := asin(w.y) - asin(d.y)
		if absf(dy) < 0.006 and absf(dp) < 0.006: break
		if per == 0.0:      # how far he turns for each step of the mouse
			var y0: float = main.view.yaw
			move(Vector2(20, 0))
			await wait(0.3)
			per = wrapf(main.view.yaw - y0, -PI, PI) / 20.0
			if absf(per) < 1e-6:
				say("!! the mouse does not turn him")
				return
			continue
		move(Vector2(clampf(dy / per * 0.4, -160.0, 160.0), clampf(-dp / absf(per) * 0.4, -120.0, 120.0)))
		await get_tree().process_frame
		await get_tree().process_frame
	await wait(0.12)

func move(by: Vector2) -> void:
	var m := InputEventMouseMotion.new()
	m.screen_relative = by
	m.relative = by
	Input.parse_input_event(m)

func walk(to: Vector3) -> void:
	await see(Vector3(to.x, h().p.y + 1.2, to.z))
	key_event(KEY_W, true)
	var end := Time.get_ticks_msec() + 6000
	while Time.get_ticks_msec() < end and Vector2(h().p.x - to.x, h().p.z - to.z).length() > 0.6:
		var w := atan2(to.x - h().p.x, to.z - h().p.z)
		main.view.yaw = w
		await get_tree().process_frame
	key_event(KEY_W, false)
	if Vector2(h().p.x - to.x, h().p.z - to.z).length() > 1.0: say("!! he does not get to %s, but to %s" % [to, h().p])
	await wait(0.2)

extends "res://tests/points_look.gd"
## The light on the point he holds a piece by (ui/points.gd): that the lit corner is the one held, for every kind of piece and every one of its points as Q goes through them; that it gets there in an eighth of a second and is
## never lost on the way; that what it goes to is lit where the piece goes; that the other points show and go away again, the words are lit and go out, and with nothing held there is nothing; and what it costs.
##   T=170 L=900 LIGHT=1 GODOT="--fixed-fps 60 --headless" sh tools/run.sh ground=build bot=points_test most=160 [part=held,way,ends,cost]

func want(yes: bool, what: String) -> bool:
	if not yes: super(yes, what)
	elif main.args.has("all"): say("   ok: " + what)
	return yes

func play() -> void:
	c = Grounds.spot(0.0, 26.0)
	main.building(true, "wall")
	for part: String in str(main.args.get("part", "held,way,ends,cost")).split(","):
		say("== " + part)
		await call("_do_" + part)

## The point of the piece in the world as it is drawn just now.
func point() -> Vector3:
	var g: Ghosts = Build.it.ghost
	return Transform3D(Basis(Vector3.UP, g.a), g.at) * Points.of(Snap.of_size(Builder.k))[Points.pick]

func on_glass(w: Vector3) -> Vector2: return main.cam.unproject_position(w)

## How far the light lies from the point he holds, in points of the glass; what of it is lit; and whether the edges run out from there.
func _do_held() -> void:
	var n := 0
	var worst := 0.0
	for k: String in WITH:
		var to := await before(k, 8.0)
		want(UiPoints.it != null and not UiPoints.it._now.visible, "%s: by itself no corner is lit" % k)
		tap(KEY_Q)
		await step(20)
		var many := Points.of(Snap.of_size(k)).size()
		for i in many:
			if i:
				tap(KEY_Q)
				await step(14)
			await see(to)
			var U := UiPoints.it
			if not want(U._now.visible and U._now.seg.size() > 0, "%s: point %d is lit" % [k, Points.pick]): continue
			var w := point()
			if main.cam.is_position_behind(w): continue
			var thick := (0.42 if k in Joinery.STONES or Snap.of_size(k).fam == "B" else 0.32) * U._one(main.cam, w)      # half as thick as a piece is, a little over: the light lies on its skin, the point in its middle, or on top of a beam
			var near := INF
			for s in U._now.seg: near = minf(near, Vector2(s.x, s.y).distance_to(on_glass(w)))
			worst = maxf(worst, near / U._one(main.cam, w))
			if main.args.has("all"): say("   %s %d: %.2f m" % [k, Points.pick, near / U._one(main.cam, w)])
			want(near < thick, "%s: point %d is lit where it is: %.0f points of the glass off" % [k, Points.pick, near])
			# no other of its points is nearer to the light
			var L := Points.of(Snap.of_size(k))
			var g: Ghosts = Build.it.ghost
			var X := Transform3D(Basis(Vector3.UP, g.a), g.at)
			var at: Vector3 = X * (U._edges[0][0] as Vector3)
			for j in L.size(): want(j == Points.pick or (X * L[j]).distance_to(at) > w.distance_to(at) - 0.001 or (X * L[j]).distance_to(w) < 0.3, "%s: and not point %d instead of %d" % [k, j, Points.pick])
			if Points.goes != null: want(U._goes.visible and w.distance_to(Points.goes) < 0.05, "%s: point %d: what it goes to is lit, and it is there: %.2f m" % [k, Points.pick, w.distance_to(Points.goes)])
			else: want(not U._goes.visible, "%s: it goes to nothing and nothing is lit" % k)
			n += 1
	say("   %d points of %d kinds, the light no farther than %.2f m from the point" % [n, WITH.size(), worst])

## From one corner to the next: every frame there is a light, it only comes nearer, and in an eighth of a second it is there.
func _do_way() -> void:
	for k: String in ["wall", "roof", "floorP", "post"]:
		await before(k, 8.0)
		tap(KEY_Q)
		await step(40)
		for round_ in 5:
			tap(KEY_Q)
			var last := INF
			var there := -1
			for f in 16:
				await step(1)
				var U := UiPoints.it
				if U._since > 0.5: continue      # the key is not down yet
				if not want(U._now.visible and U._now.seg.size() > 0, "%s: a light all the way" % k): break
				var way: float = (U._from.lerp(U._at, UiPoints._ease(U._since / UiPoints.RUN)) - U._at).length()
				want(way <= last + 0.001, "%s: always nearer" % k)
				last = way
				if there < 0 and way < 0.001: there = roundi(U._since * 60.0)
			want(there >= 0 and there <= 8, "%s: there after %d frames" % [k, there])
		await step(6)

## The other points, the words, and nothing.
func _do_ends() -> void:
	await before("wall", 8.0)
	tap(KEY_Q)
	await step(4)
	want(UiPoints.it._others.size() > 10 and UiPoints.word_lit() > 0.9, "after Q the others show, and the words are lit: %d, %.2f" % [UiPoints.it._others.size(), UiPoints.word_lit()])
	await secs(1.0)
	want(UiPoints.word_lit() == 0.0, "the words are lit no more")
	await secs(1.2)
	want(UiPoints.it._others.is_empty() and UiPoints.it._now.visible, "the others are gone, the one he holds is lit still")
	tap(KEY_R)
	await step(3)
	want(Points.pick < 0 and not UiPoints.it._now.visible and not UiPoints.it._goes.visible, "R: it finds its place by itself, and nothing is lit")
	tap(KEY_Q)
	await step(4)
	tap(KEY_X)
	await step(3)
	want(Builder.freely and not UiPoints.it._now.visible, "laid freely it is held by no point, and nothing is lit")
	tap(KEY_Q)
	await step(4)
	want(not Builder.freely and UiPoints.it._now.visible, "Q: held by a point again, and that is lit")
	tap(KEY_F)
	await step(4)
	want(not UiPoints.it._now.visible, "he takes down: nothing is lit")
	tap(KEY_F)
	await step(4)
	main.building(false)
	await step(4)
	want(not UiPoints.it._now.visible and UiPoints.it._others.is_empty(), "the mallet put away: nothing is lit")
	main.building(true, "wall")

func _do_cost() -> void:
	for k: String in ["wall", "floorP", "post", "chest"]:
		await before(k, 8.0)
		var g: Ghosts = Build.it.ghost
		var take := func() -> float:
			var t := Time.get_ticks_usec()
			for i in 200:
				UiPoints.show_marks(Points.marks(Transform3D(Basis(Vector3.UP, g.a), g.at), Snap.of_size(k), main.cam.global_position) if Points.pick >= 0 else {}, 1)
			return (Time.get_ticks_usec() - t) / 200.0
		var none: float = take.call()
		tap(KEY_Q)
		await secs(2.2)
		var held: float = take.call()
		Points.next(Snap.of_size(k), 1)
		await step(3)
		var t := Time.get_ticks_usec()
		UiPoints.it.queue_redraw()
		for i in 50: Points.of(Snap.of_size(k))
		say("   %s: nothing held %.1f us, held %.1f us" % [k, none, held])
		want(none < 5.0 and held < 100.0, "%s costs no more than a tenth of a millisecond" % k)

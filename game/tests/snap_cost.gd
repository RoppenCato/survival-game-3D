extends SceneTree
## What a look costs among six hundred pieces, part by part:  sh tools/test.sh snap_cost
func _initialize() -> void: run.call_deferred()
func run() -> void:
	Land.start(Data.info("info.json"), Node3D.new())
	var main := Node3D.new()
	root.add_child(main)
	Build.start(main)
	var L := House.great(-24.0, 36.0)
	for q: Array in L: Build.place(q[0], q[1], q[2], q[3], q[4])
	print(Build.parts.size(), " pieces, ", Snap.corners.size(), " corners")
	var him := Vector3(-24, L[0][2], 36)
	for k: String in ["wall", "roof", "roofO"]:
		for w in ["within", "outside"]:
			var h := him if w == "within" else him + Vector3(0, 0, 18)
			var tl := 0
			var ta := 0
			var most := 0
			var n := 0
			for i in 121:
				var a := i * 0.0525
				if w == "outside": a = PI + sin(i * 0.05) * 0.8
				var d := Vector3(sin(a), 0.12 if w == "outside" else -0.12, cos(a)).normalized()
				var eye := h + Vector3(0, 1.62, 0) - d * 5.0
				var t0 := Time.get_ticks_usec()
				var s := Build.look(eye, d, h, 8.0)
				var t1 := Time.get_ticks_usec()
				Build.aim(k, s, eye, d, h, null, false, null, null)
				var t2 := Time.get_ticks_usec()
				if i == 0: continue
				tl += t1 - t0
				ta += t2 - t1
				most = maxi(most, t2 - t0)
				for p: Snap.Place in Snap._pool.values(): if p.seen == Snap._look_no: n += 1
			print("%s %s: look %.2f, aim %.2f, most %.2f ms; places measured %d, known %d" % [k, w, tl / 120e3, ta / 120e3, most / 1e3, n / 120, Snap._pool.size()])
	quit()

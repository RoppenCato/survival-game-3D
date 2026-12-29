extends SceneTree
## What it costs to lay a wall or a floor out anew, kind by kind:  sh tools/test.sh joinery_test
func _initialize() -> void: run.call_deferred()
func run() -> void:
	Land.start(Data.info("info.json"), Node3D.new())
	for k: String in Joinery.KINDS:
		var t := Time.get_ticks_usec()
		Joinery.shape(k, 0)
		var first := Time.get_ticks_usec() - t
		var n := 0
		var all := 0
		var most := 0
		for w in 12:
			var c := Fit.Cut.new()
			c.x1 = 0.9 - w * 0.1
			t = Time.get_ticks_usec()
			var m := Joinery.shape(k, 0, c)
			var u := Time.get_ticks_usec() - t
			all += u
			most = maxi(most, u)
			n = m.surface_get_array_len(0)
		t = Time.get_ticks_usec()
		for i in 100: Joinery.shape(k, 0)
		print("%-9s first %.1f ms, laid out %.2f, most %.2f, known %.4f; %d corners" % [k, first / 1e3, all / 12e3, most / 1e3, (Time.get_ticks_usec() - t) / 1e5, n])
	quit()

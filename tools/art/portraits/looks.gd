extends SceneTree
## What each villager wears and in which colours, as folk.gd draws it, for make.py:  OUTJ=<file.json> godot --headless --path game --script <this>
func _initialize() -> void:
	go.call_deferred()
func go() -> void:
	var out := {}
	for vi in Folk.WHO:
		var L: Array = Folk.WHO[vi]
		for i in L.size():
			var rnd := RandomNumberGenerator.new()
			rnd.seed = int(vi) * 131 + i * 17 + 5
			var q := Folk.Soul.new()
			q.n = L[i][0]; q.role = L[i][1]; q.woman = L[i][2]
			var o := Folk._looks(q, rnd)
			var t := {}
			for k in o.tint: t[k] = (o.tint[k] as Color).to_html(false)
			out[q.n] = {"role": q.role, "woman": q.woman, "wear": o.wear, "tint": t, "tall": o.tall}
	var f := FileAccess.open(OS.get_environment("OUTJ"), FileAccess.WRITE)
	f.store_string(JSON.stringify(out, " "))
	f.close()
	quit()

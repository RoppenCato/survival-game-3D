extends SceneTree
## What each villager wears and in which colours, as folk.gd draws it, for make.py:  OUTJ=<file.json> godot --headless --path game --script <this>
func _initialize() -> void:
	go.call_deferred()
func go() -> void:
	var out := {}
	var all := {}
	for w: String in ["south", "north"]:      # those of the other waters who have a page in the book; home water's after them, for Eadric is met in both
		var P: Dictionary = Waters.about(w).people
		for vi: String in P: all[w + vi] = P[vi]
	for vi in Folk.WHO: all[str(vi)] = Folk.WHO[vi]
	for key: String in all:
		var L: Array = all[key]
		var vi := key.trim_prefix("south").trim_prefix("north")
		for i in L.size():
			var rnd := RandomNumberGenerator.new()
			rnd.seed = int(vi) * 131 + i * 17 + 5
			if L[i].size() > 3 and L[i][3].has("troll") or L[i][1] == null: continue
			var q := Folk.Soul.new()
			if L[i].size() > 3: q.more = L[i][3]
			q.i = i
			q.n = L[i][0]; q.role = L[i][1]; q.woman = L[i][2]
			var o := Folk._looks(q, rnd)
			var t := {}
			for k in o.tint: t[k] = (o.tint[k] as Color).to_html(false)
			out[q.n] = {"role": q.role, "woman": q.woman, "wear": o.wear, "tint": t, "tall": o.tall}
	var f := FileAccess.open(OS.get_environment("OUTJ"), FileAccess.WRITE)
	f.store_string(JSON.stringify(out, " "))
	f.close()
	quit()

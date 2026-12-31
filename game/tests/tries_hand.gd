extends "res://tests/yard_house.gd"
## The ten builds laid as he lays them who plays: for every piece he goes where he sees its place, looks there, turns the wheel, presses; and is told how many came at the first look, how many at another, and which never did.
##   GODOT="--fixed-fps 60" T=290 sh tools/run.sh ground=build bot=tries_hand only=hut most=270 [why=1, or 2: at every first look that did not do] [rows=1: only what the rows are] [wheel=1: he turns the wheel where it lies the other way, and it is told how often] [from=0 to=60: these rows of the plan alone; what comes before them stands already]

func play() -> void:
	for name_: String in str(main.args.get("only", "hut")).split(","):
		var T: Node = load("res://tests/tries_plans.gd").new()
		T.main = main
		T.build(name_)
		Builder._deeds = []
		if not main.hands.build: main.building(true, "floor")
		first = 0
		second = 0
		none = 0
		notches = 0
		for r: Variant in T.rows.slice(0, int(main.args.get("from", "0"))): T.lay_row(r)
		if main.args.has("rows"):
			for i in range(int(main.args.get("from", "0")), mini(int(main.args.get("to", "100000")), T.rows.size())): say("%d: %s" % [i, T.told(T.rows[i])])
			continue
		var by := {}      # kind -> [first, another, never]
		for r: Variant in T.rows.slice(int(main.args.get("from", "0")), int(main.args.get("to", "100000"))):
			if Builder.is_brush(r.k) or r.k == "push" or Build.KIND[r.k].fam in ["N", "U"]:
				if not T.lay_row(r): say("!! not laid by its number: %s" % T.told(r))
				continue
			var at: Vector3 = T.O + r.at
			var was := [first, second, none]
			if Build.parts.is_empty():      # the first has nothing to go by
				Build.place(r.k, at.x, at.y, at.z, r.a)
				continue
			if r.v >= 0 and Looks.has(r.k): Looks.chosen[r.k] = [r.v, r.inn]
			else: Looks.chosen.erase(r.k)
			await raise([[r.k, at.x, at.y, at.z, r.a]], Build.parts[0])
			var L: Array = by.get_or_add(r.k, [0, 0, 0])
			L[0] += first - was[0]
			L[1] += second - was[1]
			L[2] += none - was[2]
		say("== %s: %d at the first look, %d at another, %d never%s" % [name_, first, second, none, "; %d notches of the wheel" % notches if notches else ""])
		for k: String in by: if by[k][1] + by[k][2] > 0: say("     %s: %d, %d, %d" % [k, by[k][0], by[k][1], by[k][2]])
		T.free()

extends "res://tests/tries_look.gd"
## A thing or two of what he builds, seen from four sides:   ... ground=build bot=stone_look things=claim3,runeS out=C:/folder [clock=17]
func play() -> void:
	main.building(false)
	flat()
	Build.clear()
	main.hud.visible = false
	var x := 0.0
	for k: String in str(main.args.get("things", "claim3")).split(","):
		var p: Variant = Build.place(k, O.x + x, Land.height(O.x + x, O.z), O.z, 0.0)
		if want(p != null, k + " stands"): p.pop = 1.0
		x += 2.2
	Yard.hour = float(main.args.get("clock", 11.0))
	await tp(O.x + 30.0, O.z + 30.0, O.x, O.z)
	await secs(2.0)
	var mid := Vector3((x - 2.2) / 2.0, 0.6, 0)
	for i: int in [0, 2]:
		var a := i * TAU / 4.0
		await shot("side%d" % i, mid + Vector3(sin(a) * float(main.args.get("off", 4.5)), 1.6, cos(a) * float(main.args.get("off", 4.5))), mid)

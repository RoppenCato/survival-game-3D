extends Bot
## Everybody who lives in Skuggaby, as they are dressed, side by side:   sh tools/run.sh water=north bot=north_folk out=C:/folder [hour=11]

class One:
	var fig: Fig
	var p := Vector3.ZERO
	var x: float:
		get: return p.x
	var y: float:
		get: return p.y
	var z: float:
		get: return p.z
	var yaw := 0.0
	var v := 0.0
	var sv := 0.0
	var d := 3.0
	var alive := true
	var held := false
	var K := {}
	var a := {}
	var st := "graze"
	var t := 0.0
	var wt := 0.6
	var up := 0.0
	var gave := 0.0
	var one := {}
	var role := ""
	var o := {}
	func calm() -> bool: return st == "graze"

var row := []

func play() -> void:
	await until(func(): return not h().one.get("root", false), 20.0)
	Play.S.day.t = float(main.args.get("hour", "11"))
	await tp(10, 14, 10, 30)
	await until(func(): return Folk._places[0].laid, 20.0)
	main.hud.visible = false
	main.free_eye = true
	var L := Folk.list.filter(func(q): return not q.more.has("troll"))
	say("%d people" % L.size())
	var at := Vector3(-14, 0, 22)
	for i in L.size():
		var rnd := RandomNumberGenerator.new()
		rnd.seed = i
		var f := Fig.person(Folk._looks(L[i], rnd))
		main.add_child(f)
		f.position = Vector3(at.x + (i % 7) * 1.25, 0, at.z + (i / 7) * 14.0)
		f.position.y = Land.height(f.position.x, f.position.z)
		f.rotation.y = 0.0 if i < 99 else PI
		row.append(One.new())
		row[-1].fig = f
		row[-1].p = f.position
		row[-1].role = L[i].role
	for j in ceili(L.size() / 7.0):
		var m := at + Vector3(3.75, 0, j * 14.0)
		m.y = Land.height(m.x, m.z)
		main.cam.global_position = m + Vector3(0, 1.7, 6.2)
		main.cam.look_at(m + Vector3(0, 0.95, 0))
		main.cam.fov = 42.0
		for n in 40:
			for q: One in row: Man.worker(q, 0.03, h(), {"floor": func(x: float, z: float) -> float: return Land.height(x, z)})
			await step(1)
		await pic("folk_%d" % j)

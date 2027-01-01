extends "res://tests/panels_look.gd"
## The butcher's things and himself on the building ground, set where one asks for them and looked at from where one asks (Bruce, 2027-01-01):
##   GODOT="--fixed-fps 60" W=3440 H=1440 T=110 sh tools/run.sh ground=build bot=butcher_look out=C:/folder "set=hookBeam:0,0,0,0/hangBoar:-.81,2.2,0,0" "see=front:0,1.7,5:0,1.1,0:40/..." [who=butcher,arnor] [clock=19.6] [far=1: the far shapes] [held=1: nothing thins out before the eye]
## set: name:x,height,z,yaw. see: name:eye:what it looks at:lens in degrees. who: people in a row at x 0 and on, 1.1 m apart, z 0 (butcher is Folk's own line for him, BUTCHER below). Heights are over the ground.

const BUTCHER := {"wear": ["head_butcher", "head_butcher_hair", "shirtBroad", "shirtBroad_trim", "forearms", "apronHide", "apronHide_trim", "trousers", "boots"],
	"tint": {"shirtBroad": Color("d6c8a8"), "shirtBroad_trim": Color("d9ccae"), "trousers": Color("6a5a4a")}, "tall": 1.0}
const ARNOR := {"file": "arnor", "wear": ["body"]}

func _v(s: String) -> Vector3:
	var p := s.split_floats(",")
	return Vector3(p[0], p[1], p[2])

func play() -> void:
	if main.args.has("clock"): Yard.hour = float(main.args.clock)
	main.building(false)
	Build.clear()
	_stand("flat", 0.0)
	main.hud.visible = false
	h().place(O + Vector3(0, 0, 40), 0.0)
	var lod := int(main.args.get("far", "0"))
	for q: String in str(main.args.get("set", "")).split("/", false):
		var at := q.get_slice(":", 1).split_floats(",")
		var m := Things.it.one(q.get_slice(":", 0), lod)
		if main.args.has("held"): m.material_override = Things.it.mats.held      # it does not thin out before the eye
		m.position = O + Vector3(at[0], at[1], at[2])
		m.rotation.y = at[3] if at.size() > 3 else 0.0
		main.add_child(m)
	var L: Array[Fig] = []
	var clips := str(main.args.get("clip", "idle")).split(",")
	for w: String in str(main.args.get("who", "")).split(",", false):
		var f: Fig
		if w in ["boar", "deer", "wolf"]: f = Fig.beast(w)
		elif w == "butcher": f = Fig.person(BUTCHER)
		elif w == "arnor": f = Fig.person(ARNOR)
		else: f = Fig.person(Garb.look(w, L.size()))
		f.position = O + Vector3(float(main.args.get("x", "0")) + L.size() * 1.1, 0, float(main.args.get("z", "0")))
		f.rotation.y = float(main.args.get("yaw", "0"))
		main.add_child(f)
		f.play(clips[mini(L.size(), clips.size() - 1)])
		L.append(f)
	for i in 70:
		for f in L: f.tick(1.0 / 60.0)
		await step()
	for q: String in str(main.args.see).split("/", false):
		main.cam.fov = float(q.get_slice(":", 3)) if q.get_slice_count(":") > 3 else 54.0
		for i in 14:
			for f in L: f.tick(1.0 / 60.0)
			await step()
		await from(q.get_slice(":", 0), O + _v(q.get_slice(":", 1)), O + _v(q.get_slice(":", 2)))

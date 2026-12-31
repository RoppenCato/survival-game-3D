extends "res://tests/panels_look.gd"
## Shapes of the game set out side by side on the building ground, in the game's own light, to see what there is and how a new one looks beside it.
##   GODOT="--fixed-fps 60" W=2400 H=1100 T=170 sh tools/run.sh ground=build bot=shelf_look out=C:/folder names=barrel,basket,... [each=5: so many in a picture] [up=0] [clock=19.6] [mat=lit] [yaw=0.4]

func play() -> void:
	if main.args.has("clock"): Yard.hour = float(main.args.clock)
	Build.clear()
	_stand("flat", 0.0)
	var names := Array(str(main.args.names).split(","))
	var each := int(main.args.get("each", "5"))
	var n := 0
	while names.size():
		var some := names.slice(0, each)
		names = names.slice(each)
		var all: Array[MeshInstance3D] = []
		var x := 0.0
		var tall := 0.6
		for k: String in some:
			var m := Shades.mesh(k)
			if m == null:
				say("no shape " + k)
				continue
			var b := m.get_aabb()
			var w := maxf(b.size.x, b.size.z)
			var i := MeshInstance3D.new()
			i.mesh = m
			i.material_override = Things.it.mats[str(main.args.get("mat", "thing"))]
			i.position = O + Vector3(x + w / 2.0, float(main.args.get("up", "0")) - minf(0.0, b.position.y), 0)
			i.position.y += Land.height(i.position.x, i.position.z) - O.y
			i.rotation.y = float(main.args.get("yaw", "0.45"))
			main.add_child(i)
			all.append(i)
			x += w + 0.5
			tall = maxf(tall, b.end.y - minf(0.0, b.position.y))
			say("%s at %.1f: %s %s, %d corners" % [k, i.position.x - O.x, b.position.snapped(Vector3.ONE * 0.01), b.size.snapped(Vector3.ONE * 0.01), (m.surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3])
		var mid := O + Vector3((x - 0.5) / 2.0, tall * 0.42 + float(main.args.get("up", "0")), 0)
		var far := maxf(maxf(x * 0.62 / tan(deg_to_rad(27.0)) / (get_viewport().get_visible_rect().size.aspect()), tall * 1.15), 1.3)
		h().place(mid + Vector3(0, 0, 40), 0.0)
		await from("shelf_%d" % n, mid + Vector3(0, far * float(main.args.get("high", "0.32")), far), mid)
		n += 1
		for i in all: i.queue_free()

extends SceneTree
## How high the faces of rock are, square by square, and where the turf and the ivy on them touch what they lie on: tools/world/crag_tops.json, for crag.py (laid_down). Once more when tools/sculpt changes one of them:
##   <godot console> --path game --headless --script C:/.../tools/world/crag_tops.gd -- C:/.../tools/world/crag_tops.json          (no window, a second)
const PER := 5.0          # squares to a metre

func _init() -> void:
	var o := {}
	for n: String in ["city_crag_1", "city_crag_2", "city_crag_3", "city_crag_4", "city_crag_5", "city_crag_6", "city_cragSod_1", "city_cragSod_2", "city_cragGreen_1", "city_cragGreen_2"]:
		var m: Mesh = load("res://shapes/%s.0.res" % n)
		var t := m.generate_triangle_mesh()
		var b := m.get_aabb()
		var rock := n.begins_with("city_crag_")
		var rows := []
		var nx := ceili(b.size.x * PER)
		var nz := ceili(b.size.z * PER)
		for j in nz:
			for i in nx:
				var p := Vector3(b.position.x + (i + 0.5) / PER, 0, b.position.z + (j + 0.5) / PER)
				p.y = b.end.y + 1.0 if rock else b.position.y - 1.0
				var h := t.intersect_ray(p, Vector3.DOWN if rock else Vector3.UP)
				if rock: rows.append(snappedf(h.position.y, 0.01) if h else null)
				elif h: rows.append([snappedf(p.x, 0.01), snappedf(p.z, 0.01), snappedf(h.position.y, 0.01)])
		o[n] = {"x0": snappedf(b.position.x, 0.001), "z0": snappedf(b.position.z, 0.001), "nx": nx, "nz": nz, "per": PER, "top": rows} if rock else rows
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	f.store_string(JSON.stringify(o))
	f.close()
	quit()

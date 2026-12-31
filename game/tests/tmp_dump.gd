extends Bot
func play() -> void:
	for q: Array in [["logs", 1, 1, 2], ["logs", 0, 2, 3], ["logBig", 1, 1, 2], ["logBig", 0, 3, 4]]:
		var m := Joinery.shape(q[0], q[1], null, 1 + 16 * int(q[2]), 1 + 16 * int(q[3]))
		var a := m.surface_get_arrays(0)
		var o := {"v": [], "n": [], "c": Array(a[Mesh.ARRAY_CUSTOM0]), "i": Array(a[Mesh.ARRAY_INDEX]), "p": Array(Joinery._parts["joined.%s.%d" % [q[0], q[1]]])}
		for v: Vector3 in a[Mesh.ARRAY_VERTEX]: o.v.append_array([v.x, v.y, v.z])
		for v: Vector3 in a[Mesh.ARRAY_NORMAL]: o.n.append_array([v.x, v.y, v.z])
		var f := FileAccess.open("%s/run.%s.%d.json" % [out, q[0], q[1]], FileAccess.WRITE)
		f.store_string(JSON.stringify(o))
		f.close()

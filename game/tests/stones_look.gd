extends Bot
## Raw shapes of tools/sculpt/masonry.py side by side before they are in the game: sets=C:/a,C:/b folders of .res; each stood up as a wall three wide and two high, plain and limewashed.
func play() -> void:
	main.hud.visible = false
	var c := Grounds.spot(0.0, 26.0)
	await tp(c.x + 30.0, c.z + 40.0, c.x, c.z)
	var i := 0
	for f: String in str(main.args.sets).split(","):
		for lime in 2:
			var X := Vector3(c.x + i * 5.2 - 13.0, c.y, c.z)
			i += 1
			for y in 2: for x in 2:
				var m: ArrayMesh = load("%s/masonry.wall%d.0.res" % [f, (x + y * 2 + lime) % 3])
				if lime:
					var a := m.surface_get_arrays(0)
					a[Mesh.ARRAY_CUSTOM0] = m.get_meta("lime")
					a[Mesh.ARRAY_TANGENT] = null
					m = ArrayMesh.new()
					m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
				var q := MeshInstance3D.new()
				q.mesh = m
				q.material_override = Build._mat
				q.position = X + Vector3(x * 2.0, y * 2.8, 0)
				main.add_child(q)
	if main.args.has("old"):
		for y in 2: for x in 2: Build.place("stoneT", c.x - 18.0 + x * 2, c.y + y * 2.8, c.z)
	Yard.hour = 11.0
	await step(10)
	main.free_eye = true
	for e: Array in [["far", Vector3(-3, 1.8, 17), Vector3(-1.5, 2.6, 0)], ["near", Vector3(-9, 1.7, 5.5), Vector3(-9.5, 2.0, 0)], ["near2", Vector3(2, 1.7, 5.5), Vector3(1.5, 2.0, 0)]]:
		main.cam.look_at_from_position(c + e[1], c + e[2])
		await step(20)
		main.cam.look_at_from_position(c + e[1], c + e[2])
		await pic(e[0])

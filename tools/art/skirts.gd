extends SceneTree
## What tools/sculpt/skirts.py made, packed for the game (game/src/skirts.gd): corners and faces part by part, in each part from the top down, so that as much of it as the depth asks is one cut through the lists.
## The shape bears three of them. "parts", eight numbers each: from which corner, from which face, to which face, its role, its number in it, from x, to x, its top. "tops": how far down each face begins.
## "upto": how many of the part's corners the faces so far use.
##   engine/Godot_v4.8-stable_win64_console.exe --path game --headless --script ../tools/art/skirts.gd -- <work>/skirts

const COLOUR := Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT

func _init() -> void:
	var stem := OS.get_cmdline_user_args()[0]
	var J: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(stem + ".json"))
	var said: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(stem + ".parts.json"))
	var B := FileAccess.get_file_as_bytes(stem + ".bin")
	var out := ProjectSettings.globalize_path("res://").path_join("../assets/models/shapes")
	for name_: String in J:
		var m := _made(J[name_].lods[0], said[name_], B)
		for to in [out, "res://shapes"]: ResourceSaver.save(m, "%s/joined.%s.0.res" % [to, name_], ResourceSaver.FLAG_COMPRESS)
	quit()

func _made(d: Dictionary, roles: Array, B: PackedByteArray) -> ArrayMesh:
	var P := []                       # for each part its corners, and its faces
	for i in roles.size(): P.append([[], []])
	var at := PackedVector3Array()
	var n := PackedVector3Array()
	var of := PackedInt32Array()
	for i in int(d.v):
		var o := int(d.vo) + i * 16
		at.append(Vector3(B.decode_s16(o), B.decode_s16(o + 4), -B.decode_s16(o + 2)) * float(d.q))      # y is up in the game
		n.append(Vector3(B.decode_s8(o + 8), B.decode_s8(o + 10), -B.decode_s8(o + 9)).normalized())
		of.append(B[o + 15] + B[o + 6] * 256)
		P[of[i]][0].append(i)
	for t in int(d.t):
		var o := int(d.io) + t * 12
		P[of[B.decode_u32(o)]][1].append([B.decode_u32(o), B.decode_u32(o + 8), B.decode_u32(o + 4)])      # and a face goes round the other way
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedByteArray()
	var I := PackedInt32Array()
	var parts := PackedFloat32Array()
	var tops := PackedFloat32Array()
	var upto := PackedInt32Array()
	for i in P.size():
		var L: Array = P[i][0]
		var F: Array = P[i][1]
		var top := func(f: Array) -> float: return maxf(at[f[0]].y, maxf(at[f[1]].y, at[f[2]].y))
		F.sort_custom(func(a: Array, b: Array) -> bool: return top.call(a) > top.call(b))
		var no := {}
		var from := V.size()
		var first := tops.size()
		var x0 := 9.0
		var x1 := -9.0
		for f: Array in F:
			for v: int in f:
				if not no.has(v):
					no[v] = no.size()
					V.append(at[v])
					N.append(n[v])
					var o := int(d.vo) + v * 16
					C.append_array([B[o + 12], B[o + 13], B[o + 14], 0])
					x0 = minf(x0, at[v].x)
					x1 = maxf(x1, at[v].x)
				I.append(no[v] + from)
			tops.append(-top.call(f))
			upto.append(no.size())
		parts.append_array([from, first, tops.size(), roles[i][0], roles[i][1], x0, x1, -tops[first]])
	var o := []
	o.resize(Mesh.ARRAY_MAX)
	o[Mesh.ARRAY_VERTEX] = V
	o[Mesh.ARRAY_NORMAL] = N
	o[Mesh.ARRAY_CUSTOM0] = C
	o[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o, [], {}, COLOUR)
	m.set_meta("parts", parts)
	m.set_meta("tops", tops)
	m.set_meta("upto", upto)
	print(V.size(), " corners, ", P.size(), " parts")
	return m

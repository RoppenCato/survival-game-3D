extends SceneTree
## What tools/sculpt/masonry.py made, packed for the game (game/src/masonry.gd): corners and faces stone by stone, those that only close an end last, so that a wall that goes on is the first part of the lists.
## Each shape bears "parts", ten numbers a stone: from which corner, to which, its role, its course + 32 * its run, from x, to x, from y, to y, from z, to z; "faces": from which corner of a face, to which; "lime": its paint when it is limewashed.
##   engine/Godot_v4.8-stable_win64_console.exe --path game --headless --script ../tools/art/masonry.gd -- <work>/masonry [name ..]

const COLOUR := Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
const LAST := [2, 3]      ## Masonry.LEFT, RIGHT

func _init() -> void:
	var want := OS.get_cmdline_user_args()
	var stem := want[0]
	want.remove_at(0)
	var J: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(stem + ".json"))
	var said: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(stem + ".parts.json"))
	var lime: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(stem + ".lime.json"))
	var B := FileAccess.get_file_as_bytes(stem + ".bin")
	var out := ProjectSettings.globalize_path("res://").path_join("../assets/models/shapes")
	for name_: String in J:
		if want and not name_ in want: continue
		var m := _made(J[name_].lods[0], said[name_], lime[name_], B)
		for to in [out, "res://shapes"]: ResourceSaver.save(m, "%s/%s.0.res" % [to, name_], ResourceSaver.FLAG_COMPRESS)
		print(name_, "  ", m.surface_get_array_len(0), " corners, ", m.surface_get_array_index_len(0) / 3, " faces, ", said[name_].size(), " parts")
	quit()

func _made(d: Dictionary, roles: Array, lime: Array, B: PackedByteArray) -> ArrayMesh:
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
		P[of[B.decode_u32(o)]][1].append_array([B.decode_u32(o), B.decode_u32(o + 8), B.decode_u32(o + 4)])      # and a face goes round the other way
	var order := range(P.size())
	order.sort_custom(func(a: int, b: int) -> bool: return [LAST.find(int(roles[a][0])), a] < [LAST.find(int(roles[b][0])), b])
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedByteArray()
	var W := PackedByteArray()
	var I := PackedInt32Array()
	var parts := PackedFloat32Array()
	var faces := PackedInt32Array()
	for i: int in order:
		var from := V.size()
		var first := I.size()
		var no := {}
		for f: int in P[i][1]:      # corners nothing uses (the backs left out) are left out
			if not no.has(f):
				no[f] = V.size()
				V.append(at[f])
				N.append(n[f])
				var o := int(d.vo) + f * 16
				C.append_array([B[o + 12], B[o + 13], B[o + 14], 0])
				W.append_array([int(lime[f][0]), int(lime[f][1]), int(lime[f][2]), 0])
			I.append(no[f])
		var lo := Vector3.ONE * 99.0
		var hi := -lo
		for j in range(from, V.size()):
			lo = lo.min(V[j])
			hi = hi.max(V[j])
		parts.append_array([from, V.size(), roles[i][0], roles[i][1], lo.x, hi.x, lo.y, hi.y, lo.z, hi.z])
		faces.append_array([first, I.size()])
	var o := []
	o.resize(Mesh.ARRAY_MAX)
	o[Mesh.ARRAY_VERTEX] = V
	o[Mesh.ARRAY_NORMAL] = N
	o[Mesh.ARRAY_CUSTOM0] = C
	o[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o, [], {}, COLOUR)
	if roles.size() == 1 and int(roles[0][0]) == 4 and parts[8] > -0.09: return m      # the gate's leaves: whole, and shaded as doors are
	m.set_meta("parts", parts)
	m.set_meta("faces", faces)
	m.set_meta("lime", W)
	return m

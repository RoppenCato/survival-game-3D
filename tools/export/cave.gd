extends SceneTree
## Packs what tools/world/cave.js made into one file the game reads in a thread: game/data/cave.res (its parts are kept as metadata; src/cave.gd says which). tools/world/cave.sh calls both.
##   engine/Godot_v4.8-stable_win64_console.exe --path game --headless --script "<repo>/tools/export/cave.gd" -- "<repo>/build/raw/cave"

const COLOUR := Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT

var b: PackedByteArray

func _init() -> void:
	var dir: String = OS.get_cmdline_user_args()[0]
	b = FileAccess.get_file_as_bytes(dir + "/cave.bin")
	var J: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir + "/cave.json"))
	var out := Resource.new()
	out.set_meta("rock", J.rock.map(_mesh))
	for k in ["hard", "small", "thin"]: out.set_meta(k, _mesh(J[k]))
	for k in ["claw", "runes", "print", "hand", "drawn", "scratch", "soot"]:
		var p: Dictionary = J[k].picture
		var im := Image.create_from_data(int(p.w), int(p.h), false, Image.FORMAT_RGBA8, _part(p.at))
		im.generate_mipmaps()
		out.set_meta(k, _mesh(J[k].mesh))
		out.set_meta(k + "_picture", im)
	out.set_meta("light", _deep(J.light, 4))
	out.set_meta("sunlit", _deep(J.sunlit, 1))
	out.set_meta("height", _part(J.height).to_float32_array())
	out.set_meta("way", _part(J.way).to_float32_array())
	out.set_meta("clear", _part(J.clear))
	out.set_meta("bits", _part(J.bits))
	out.set_meta("edge", _part(J.edge).to_float32_array())
	# what tools/world/cave_lay.js has laid: each kind's places as a MultiMesh takes them (a transform and four numbers), what stops him, the puddles, what the floor is made of and how high it lies, with how pale the rock is there
	var lay := {}
	for k: String in J.lay: lay[k] = _part(J.lay[k]).to_float32_array()
	out.set_meta("lay", lay)
	out.set_meta("solid", _part(J.solid).to_float32_array())
	out.set_meta("puddle", _mesh(J.puddle))
	out.set_meta("kinds", Image.create_from_data(int(J.kinds.w), int(J.kinds.h), false, Image.FORMAT_RGBA8, _part(J.kinds.at)))
	out.set_meta("lies", Image.create_from_data(int(J.lies.w), int(J.lies.h), false, Image.FORMAT_RGF, _part(J.lies.at)))
	var plain := {}
	for k in ["floor", "cells", "sun", "holes", "pool", "path", "rooms", "drip", "fern", "rim", "mushroom", "oak", "hogni", "bed", "fall", "bridge", "water", "watch", "webs", "asleep", "puddles", "threads", "hung"]: plain[k] = J[k]
	plain.crawl = _on_rock(J.crawl, out.get_meta("rock"))
	plain.light = {"n": J.light.n, "s": J.light.s}
	plain.sunlit = {"n": J.sunlit.n, "s": J.sunlit.s}
	out.set_meta("plain", plain)
	var to: String = "res://data/" + str(J.get("to", "cave.res"))      # another water's cave says where it goes
	DirAccess.make_dir_recursive_absolute(to.get_base_dir())
	print("cave: ", ResourceSaver.save(out, to, ResourceSaver.FLAG_COMPRESS), ", ", FileAccess.get_file_as_bytes(to).size() / 1e6, " MB")
	quit()

## The lines small things run along, set on the rock as it is drawn: [{k, at, t: [[places, which way is out]]}].
func _on_rock(L: Array, rock: Array) -> Array:
	var skins := rock.map(func(m: ArrayMesh): return m.generate_triangle_mesh())
	var o := []
	var off := 0
	for c: Dictionary in L:
		var T := []
		for t: Array in c.t:
			var P := PackedVector3Array()
			var N := PackedVector3Array()
			for i in range(0, t.size(), 6):
				var p := Vector3(t[i], t[i + 1], t[i + 2])
				var n := Vector3(t[i + 3], t[i + 4], t[i + 5])
				var best := {}
				for j in rock.size():
					if not (rock[j] as ArrayMesh).get_aabb().grow(0.3).has_point(p): continue
					var q: Dictionary = (skins[j] as TriangleMesh).intersect_ray(p + n * 0.25, -n)
					if q and q.position.distance_to(p) < 0.35 and (best.is_empty() or q.position.distance_to(p) < best.position.distance_to(p)): best = q
				if best.is_empty():
					off += 1
					break
				P.append(best.position)
				N.append(best.normal if best.normal.dot(n) > 0.0 else -best.normal)
			if P.size() > 5: T.append([P, N])
		if T: o.append({"k": int(c.k), "at": T[0][0][0], "t": T})
	print("cave: ", o.size(), " places on the rock, ", off, " lines cut short")
	return o

func _part(at: Array) -> PackedByteArray:
	return b.slice(int(at[0]), int(at[0]) + int(at[1]))

func _mesh(s: Dictionary) -> ArrayMesh:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = _part(s.p).to_vector3_array()
	a[Mesh.ARRAY_NORMAL] = _part(s.n).to_vector3_array()
	if s.has("c"): a[Mesh.ARRAY_CUSTOM0] = _part(s.c)
	if s.has("uv"): a[Mesh.ARRAY_TEX_UV] = _part(s.uv).to_vector2_array()
	a[Mesh.ARRAY_INDEX] = _part(s.i).to_int32_array()
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, COLOUR if s.has("c") else 0)
	return m

## A picture in depth, as its sheets: the texture itself is made of them in the game.
func _deep(s: Dictionary, bytes: int) -> Array:
	var all := _part(s.at)
	var w := int(s.n[0])
	var h := int(s.n[1])
	var out := []
	for i in int(s.n[2]): out.append(Image.create_from_data(w, h, false, Image.FORMAT_RGBA8 if bytes == 4 else Image.FORMAT_R8, all.slice(i * w * h * bytes, (i + 1) * w * h * bytes)))
	return out

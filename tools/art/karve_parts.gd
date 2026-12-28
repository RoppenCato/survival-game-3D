extends SceneTree
## Cuts the small karve into what the game moves or changes (src/ship.gd): the dragon off her stem, on the slip too, and the yard and its two braces off the mast.
##   engine/Godot_v4.8-stable_win64_console.exe --path game --headless --audio-driver Dummy --script "<root>/tools/art/karve_parts.gd" -- <folder for the .res>
## Run it again after tools/export has made game/shapes anew, with res://shapes as the folder. The whole shapes stay: the villages' ships are made of them.

const COLOUR := Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
const KEELUP := 0.8          ## so high she lies on the slip

func _init() -> void:
	var to: String = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(to))
	var head := func(up: float): return func(q: AABB) -> String: return "head" if q.position.y > 1.12 + up and q.position.z > 4.2 else "rest"
	for lod in 2:
		_cut(to, "karve", lod, head.call(0.0), {"rest": "karveHull", "head": "stemDragon"})
		_cut(to, "karve_keel", lod, head.call(KEELUP), {"rest": "karveKeel"})
		_cut(to, "karve_ribs", lod, head.call(KEELUP), {"rest": "karveRibs"})
		_cut(to, "karveMast", lod, func(q: AABB) -> String:
			if q.position.y > 5.9 and q.end.y < 6.2 and q.position.z > -0.1: return "yard"
			if q.end.y > 5.9 and q.end.y < 6.2 and q.position.z < -2.5: return "right" if q.end.x > 0.0 else "left"
			return "rest", {"rest": "karvePole", "yard": "karveYard", "right": "karveBrace1", "left": "karveBrace-1"})
	quit()

## A shape in its loose pieces, each put by its box under a name; the names wanted are saved.
func _cut(to: String, n: String, lod: int, sort: Callable, names: Dictionary) -> void:
	var a := Data.mesh(n, lod).surface_get_arrays(0)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var C: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]
	var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var root := PackedInt32Array(range(V.size()))
	var top := func(i: int) -> int:
		while root[i] != i:
			root[i] = root[root[i]]
			i = root[i]
		return i
	var at := {}
	for i in V.size():          # corners that lie in one place hang together too
		var k := Vector3i((V[i] * 2000.0).round())
		if at.has(k): root[top.call(i)] = top.call(at[k])
		else: at[k] = i
	for t in range(0, I.size(), 3):
		root[top.call(I[t + 1])] = top.call(I[t])
		root[top.call(I[t + 2])] = top.call(I[t])
	var box := {}
	for i in V.size():
		var r: int = top.call(i)
		box[r] = (box[r] as AABB).expand(V[i]) if box.has(r) else AABB(V[i], Vector3.ZERO)
	var into := {}
	for r in box: into[r] = sort.call(box[r])
	for kind: String in names:
		var o := []
		o.resize(Mesh.ARRAY_MAX)
		var v := PackedVector3Array()
		var nn := PackedVector3Array()
		var c := PackedByteArray()
		var ix := PackedInt32Array()
		var new := {}
		for q in I:
			if into[top.call(q)] != kind: continue
			if not new.has(q):
				new[q] = v.size()
				v.append(V[q])
				nn.append(N[q])
				c.append_array(C.slice(q * 4, q * 4 + 4))
			ix.append(new[q])
		if ix.is_empty():
			print("!! nothing of ", n, ".", lod, " is ", kind)
			continue
		o[Mesh.ARRAY_VERTEX] = v
		o[Mesh.ARRAY_NORMAL] = nn
		o[Mesh.ARRAY_CUSTOM0] = c
		o[Mesh.ARRAY_INDEX] = ix
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o, [], {}, COLOUR | Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		ResourceSaver.save(m, to.path_join("%s.%d.res" % [names[kind], lod]), ResourceSaver.FLAG_COMPRESS)
		print("SHAPE ", names[kind], ".", lod, " ", v.size(), " corners ", m.get_aabb())

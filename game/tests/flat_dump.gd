extends Bot
## Every shape as bare numbers, for tools/art/flat.py to look for large faces without any pattern (T106):
##   sh tools/run.sh bot=flat_dump out=C:/folder [only=well,altar] most=300
## <name>.<level>.bin: how many corners, how many of the row that joins them, places, ways they face, colours (four bytes), the row. kinds.json: how far each level is seen; which water has how many.

func play() -> void:
	var kinds := {}
	var only := str(main.args.get("only", "")).split(",", false)
	var L: Array = Data.shapes().keys()
	for n: String in L:
		if only.size() and n not in only: continue
		var k: Things.Kind = Things._sort(n)
		var levels := []
		for l: Variant in [0, 1, "far"]:
			if l is int and l >= k.lods or l is String and not Data.shapes()[n].has("far"): continue
			var f := "res://shapes/%s.%s.res" % [n, l]
			if not ResourceLoader.exists(f): continue
			levels.append(l)
			_put(load(f), "%s/%s.%s.bin" % [out, n, l])
		kinds[n] = {"mat": k.mat, "full": k.full, "end": k.end, "cls": k.cls, "tree": k.tree, "levels": levels, "box": Things.box(n)}
	var f := FileAccess.open(out + "/kinds.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(kinds))
	f.close()
	say("%d shapes" % kinds.size())

func _put(m: ArrayMesh, to: String) -> void:
	var f := FileAccess.open(to, FileAccess.WRITE)
	f.store_32(m.get_surface_count())
	for s in m.get_surface_count():
		var a := m.surface_get_arrays(s)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var no: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		var c: Variant = a[Mesh.ARRAY_CUSTOM0]
		var ix: Variant = a[Mesh.ARRAY_INDEX]
		var cb := PackedByteArray()
		if c is PackedByteArray: cb = c
		elif c is PackedFloat32Array: cb = c.to_byte_array()
		var ib := PackedByteArray() if ix == null else (ix as PackedInt32Array).to_byte_array()
		f.store_32(v.size())
		f.store_32(ib.size() / 4)
		f.store_32(no.size())
		f.store_32(cb.size())
		f.store_buffer(v.to_byte_array())
		f.store_buffer(no.to_byte_array())
		f.store_buffer(cb)
		f.store_buffer(ib)
	f.close()

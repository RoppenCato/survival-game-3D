extends SceneTree
## The plain far shapes and the sheet with their pictures into the game (tools/sculpt/plain.sh): --script tools/art/plain_res.gd -- <folder of tools/sculpt/plain_pack.py> <folder for the .res>

func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var im := Image.load_from_file(a[0].path_join("sheet.png"))
	im.generate_mipmaps()
	im.compress(Image.COMPRESS_BPTC, Image.COMPRESS_SOURCE_SRGB)
	print("PLAIN sheet ", im.get_size(), " format ", im.get_format(), " ", im.get_data().size() / 1024, " kB, ", ResourceSaver.save(ImageTexture.create_from_image(im), a[1].path_join("plain.res"), ResourceSaver.FLAG_COMPRESS))
	var n := 0
	for f in DirAccess.get_files_at(a[0]):
		if not f.ends_with(".bin"): continue
		var b := FileAccess.get_file_as_bytes(a[0].path_join(f))
		var v := b.decode_u32(0)
		var i := b.decode_u32(4)
		var L := []
		L.resize(Mesh.ARRAY_MAX)
		L[Mesh.ARRAY_VERTEX] = b.slice(8, 8 + v * 12).to_vector3_array()
		L[Mesh.ARRAY_NORMAL] = b.slice(8 + v * 12, 8 + v * 24).to_vector3_array()
		L[Mesh.ARRAY_TEX_UV] = b.slice(8 + v * 24, 8 + v * 32).to_vector2_array()
		L[Mesh.ARRAY_CUSTOM0] = b.slice(8 + v * 32, 8 + v * 36)
		L[Mesh.ARRAY_INDEX] = b.slice(8 + v * 36, 8 + v * 36 + i * 4).to_int32_array()
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, L, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		if ResourceSaver.save(m, a[1].path_join(f.replace(".bin", ".far.res")), ResourceSaver.FLAG_COMPRESS) != OK: print("cannot save ", f)
		n += 1
	print("PLAIN %d shapes written" % n)
	quit()

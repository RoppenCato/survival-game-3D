extends Node
## Makes the maps of what he can stand on (src/tops.gd) from the shapes, and writes them:  sh tools/world/tops.sh [picture folder]

func _ready() -> void:
	var a: Dictionary = get_parent().args
	var all := {}
	var t0 := Time.get_ticks_msec()
	for n: String in Data.shapes():
		if not Tops.wanted(n): continue
		var d: Variant = Tops.make(n)
		if d == null:
			print("!! no shape for ", n)
			continue
		all[n] = d
		print("%s %d x %d, %.2f high%s" % [n, d.nx, d.nz, d.y1, ", two storeys" if d.top2.size() else ""])
		if a.has("out"): _picture(a.out, n, d)
	var f := FileAccess.open(ProjectSettings.globalize_path(Tops.FILE), FileAccess.WRITE)
	f.store_buffer(var_to_bytes(all).compress(FileAccess.COMPRESSION_GZIP))
	f.close()
	print("%d maps in %d ms" % [all.size(), Time.get_ticks_msec() - t0])
	get_tree().quit()

func _picture(folder: String, n: String, d: Dictionary) -> void:
	var im := Image.create_empty(d.nx, d.nz, false, Image.FORMAT_RGB8)
	for j in d.nz:
		for i in d.nx:
			var h: float = d.top[j * d.nx + i]
			var u: float = d.top2[j * d.nx + i] if d.top2.size() else Tops.NONE
			im.set_pixel(i, j, Color(clampf(h / maxf(0.3, d.y1), 0, 1) * 0.8 + 0.2 if h > Tops.NONE else 0.0, 0.5 if h > Tops.NONE else 0.0, 1.0 if u > Tops.NONE else 0.0))
	im.resize(d.nx * 3, d.nz * 3, Image.INTERPOLATE_NEAREST)
	im.save_png("%s/top_%s.png" % [folder, n])

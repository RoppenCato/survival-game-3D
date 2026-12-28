extends SceneTree
func _init() -> void:
	Data.info("info.json") if false else null
	for n in ["rowboat", "rowboatBroken", "oar", "karve", "karveMast", "karveSail", "karveSailFurled", "karveOar", "karve_keel", "karve_ribs", "slip"]:
		var m: Mesh = Data.mesh(n, 0)
		print(n, " ", m.get_aabb().position, " ", m.get_aabb().end, " ", m.get_surface_count())
	quit()

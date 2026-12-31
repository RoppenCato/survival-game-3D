extends Bot
## A COPY of a save opened and its place looked at:  bot=his_place save=C:/a/copy.save at="name:hour:x,high,z:look x,high,look z; ..." out=C:/folder   (heights over the ground there)
static var leg := 0
func play() -> void:
	leg += 1
	if leg == 1:
		Play.trial = true
		DirAccess.make_dir_recursive_absolute(Play.folder())
		var f := FileAccess.open(Play.path(75), FileAccess.WRITE)
		f.store_string(FileAccess.get_file_as_string(main.args.save))
		f.close()
		main.load_game(75)
		return
	await secs(2.0)
	main.hud.visible = false
	main.free_eye = true
	for one in str(main.args.at).split(";"):
		var q := one.strip_edges().split(":")
		Play.S.day.t = float(q[1])
		var a := q[2].split_floats(",")
		var b := q[3].split_floats(",")
		await tp(a[0], a[2])
		h().visible = false
		await secs(1.2)
		main.cam.global_position = Vector3(a[0], maxf(0.0, Land.height(a[0], a[2])) + a[1], a[2])
		main.cam.look_at(Vector3(b[0], maxf(0.0, Land.height(b[0], b[2])) + b[1], b[2]))
		await pic(q[0])
	Play.forget(75)

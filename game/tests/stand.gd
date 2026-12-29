extends Bot
## He stands where a report was told from (src/report.gd): the save of that moment, the same place, the same eye, hour and weather; a picture, and what is near him now.
##   W=1720 H=720 sh tools/run.sh bot=stand report=C:/folder/of/the/report out=C:/folder [secs=4: so long he is left there, a picture at the end]
static var opened := false

func play() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(str(main.args.report).path_join("report.json")))
	var save := str(main.args.report).path_join("now.save")
	if not opened and FileAccess.file_exists(save):
		opened = true
		Play.trial = true
		DirAccess.make_dir_recursive_absolute(Play.folder())
		var f := FileAccess.open(Play.path(3), FileAccess.WRITE)
		f.store_string(FileAccess.get_file_as_string(save))
		f.close()
		main.load_game(3)
		return
	UI.shut(true)
	await step(10)
	if d.isle == "under the ground" and not Cave.inside():
		Cave.enter()
		await until(func(): return Cave.inside() and UI.fading == null, 6.0)
	Weather.kind = d.weather
	Play.S.day.t = d.hour
	_there(d)
	await secs(0.5)
	_there(d)
	await secs(0.4)
	say("told at %s of %s; he stands at %.2f, %.2f, %.2f" % [d.p, d.water, main.hero.p.x, main.hero.p.y, main.hero.p.z])
	want(d.water == Waters.now and Vector2(main.hero.p.x, main.hero.p.z).distance_to(Vector2(d.p[0], d.p[2])) < 1.5, "he stands where it was told")
	say("near then: %s" % str(d.near).left(400))
	say("near now:  %s" % str(Report._near()).left(400))
	await _snap("stand")
	if main.args.has("secs"):
		await secs(float(main.args.secs))
		await _snap("later")

func _there(d: Dictionary) -> void:
	main.hero.p = Vector3(d.p[0], d.p[1], d.p[2])
	main.hero.yaw = d.yaw
	main.view.yaw = d.eye[0]
	main.view.pitch = d.eye[1]
	main.view.want = d.eye[2]

func _snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	if out: get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [out, n], 0.92)

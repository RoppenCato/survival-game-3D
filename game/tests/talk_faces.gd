extends "res://tests/ui_test.gd"
## Every painted face on the talk board, as it is met in the game.   W=1720 H=720 sh tools/run.sh bot=talk_faces out=C:/folder [only=arnor,gorm]

func play() -> void:
	shots = true
	await secs(1.0)
	var only: String = main.args.get("only", "")
	for f: String in DirAccess.get_files_at("res://ui/portrait"):
		if not f.ends_with(".png.import") or (only and not f.get_slice(".", 0) in only.split(",")): continue
		var n := f.get_slice(".", 0).capitalize()
		UI.speech(n, "The boats lie dry and the nets are mended. Sit down, if you have the time for it.", true)
		await secs(0.4)
		await snap("t_" + n.to_lower())
	UI.speech(null)

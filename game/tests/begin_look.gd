extends Bot
## The page a new game is begun on, with the choice of its world where there is more than one:   sh tools/run.sh bot=begin_look out=C:/folder

func play() -> void:
	UI.open("title")
	await secs(1.0)
	await press_on("New game")
	await secs(0.6)
	var t: Node = UI.it.panels.title
	want(t._worlds.all(func(b: Button) -> bool: return b.visible == (Worlds.stock().size() > 1)), "the choice stands there only where there is one")
	want(t._worlds[0].button_pressed, "and the same world is what he gets unless he asks for another")
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(main.args.out + "/begin.png")

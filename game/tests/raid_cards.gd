extends RaidBot
## The pictures of the places on the raids' board (game/ui/raid/<id>.webp), one after the other, seen from the water he comes over:  sh tools/run.sh ground=raid bot=raid_cards out=C:/folder [place=torgnes]
static var at_ := -1
## height above its middle, distance from it, how far the eye is turned from his landing
const EYE := {"skarvey": [14, 44, 0.5], "skarvik": [18, 60, 0.5], "alderholt": [16, 52, 0.6], "kirkholm": [15, 50, -0.6], "havrestad": [24, 74, 0.5], "torgnes": [26, 74, 0.5], "vesterborg": [38, 118, 0.45]}

func play() -> void:
	if at_ >= 0:
		var q: Array = EYE[Raid.here]
		var P := RaidSite.P
		main.sky.set_time(10.5) if main.sky.has_method("set_time") else null
		main.hud.visible = false
		main.hero.visible = false
		for turn: float in [q[2], -q[2]]:
			var a: float = atan2(P.land[0], P.land[1]) + turn
			main.step(0.02)
			var m := Vector3(g.x, Land.height(g.x, g.y), g.y)
			main.view.cam.global_position = m + Vector3(sin(a) * q[1], q[0], cos(a) * q[1])
			main.view.cam.fov = 38.0
			main.view.cam.look_at(m + Vector3(0, 1.5, 0))
			for i in 90: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(out + "/card_%s_%s.png" % [Raid.here, "a" if turn == q[2] else "b"])
	at_ += 1
	var L := RaidPlaces.ids() if not main.args.has("place") else [main.args.place]
	if at_ >= L.size(): return
	RaidGround.O.place = L[at_]
	RaidGround.O.hour = 10.5
	RaidGround.O.crew = []
	Main.it.ground("raid")
	await secs(60.0)

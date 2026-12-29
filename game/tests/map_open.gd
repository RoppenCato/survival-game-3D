extends Bot
## The map as M opens it, frame by frame: it must stand whole in the first frame one sees, also when new land has been found since it was last open, and never take away what stood there.
##   W=1720 H=720 sh tools/run.sh bot=map_open out=C:/folder

func play() -> void:
	await tp(-14.0, 40.0)
	UiChart.find(Vector2(-14.0, 40.0), 9.0)
	await secs(0.6)
	await _opens("first", false)
	UiChart.find(Vector2(-90.0, 20.0), 9.0)      # he has gone some way
	await secs(0.4)
	await _opens("after", true)
	await _opens("again", false)

## How much of the paper is painted, frame by frame, against what stands there two seconds later.
func _opens(n: String, pics: bool) -> void:
	await secs(0.5)
	UI.open("map")
	var L := []
	for i in 71:
		await step(1)
		await RenderingServer.frame_post_draw
		if i < 12 or i % 10 == 0:
			var shot := main.get_viewport().get_texture().get_image()
			L.append([i, _painted(shot), UI.it.panels.map.modulate.a])
			if pics and i in [0, 1, 2, 3, 4, 6, 10, 20, 40, 70]: shot.save_jpg("%s/%s_%02d.jpg" % [main.args.out, n, i])
	var whole: float = L[-1][1]
	var least := 9.0
	for q in L:
		if q[2] >= 0.99: least = minf(least, q[1] / whole)
	say("%s: %s" % [n, " ".join(L.map(func(q: Array) -> String: return "%d:%.2f(%.2f)" % [q[0], q[1] / whole, q[2]]))])
	want(least > 0.97, "%s: from the first full frame on the map is whole (%.2f of it at the least)" % [n, least])
	UI.shut()
	await secs(0.3)

## The share of the picture that is no bare paper: green or blue.
func _painted(p: Image) -> float:
	p.convert(Image.FORMAT_RGB8)
	p.resize(430, 180, Image.INTERPOLATE_BILINEAR)
	var n := 0
	for y in range(20, 150):
		for x in range(20, 410):
			var c := p.get_pixel(x, y)
			if c.r - c.b < 0.20 or c.g > c.r: n += 1
	return n / float(130 * 390)

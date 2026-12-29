extends Sheet
## A small herd of reindeer standing, grazing and in flight in the north:   W=2580 H=1080 T=200 sh tools/run.sh water=north bot=herd out=C:/folder [at=240,-100] [clock=12]

func play() -> void:
	var h: Hero = main.hero
	main.hud.visible = false
	h.one = {}
	h.fixed = null
	var q: PackedStringArray = str(main.args.get("at", "240,-100")).split(",")
	var c := Vector3(float(q[0]), 0, float(q[1]))
	c.y = Land.height(c.x, c.z)
	h.place(Vector3(c.x - 5.0, Land.height(c.x - 5.0, c.z + 9.0), c.z + 9.0), 2.6)
	var L: Array[Foe] = []
	var seen := {}
	for i in 7:
		var b := Beasts.make("deer", c.x + (i - 3) * 2.1 + 0.02 * i, c.z + [0.0, 1.8, -1.6, 0.6, 2.2, -1.0, 1.2][i], {"once": true})
		b.yaw = [1.3, 2.2, 0.4, -1.4, 1.9, -0.6, -2.0][i]
		seen["bull" if b.fig.parts.has("antlersBull") else "cow"] = seen.get("bull" if b.fig.parts.has("antlersBull") else "cow", 0) + 1
		L.append(b)
	say("the herd: %s" % seen)
	want(L.all(func(b: Foe) -> bool: return b.fig.parts.size() == 2), "each has one pair of antlers")
	mark = func() -> Array: return [c, 0.0]
	lens = 34.0
	for i in 3:
		eye = [[0.25, 11.0, 2.2, 0.85], [0.0, 7.0, 1.5, 0.95], [-0.5, 6.0, 1.7, 0.85]][i]
		ticks(70)
		await snap("herd%d" % i)
	h.place(Vector3(c.x, Land.height(c.x, c.z + 5.0), c.z + 5.0), PI)      # he comes among them
	for i in 3:
		ticks(26)
		var m := Vector3.ZERO
		for b in L: m += b.p / L.size()
		mark = func() -> Array: return [m, 0.0]
		eye = [0.9, 12.0, 2.4, 0.9]
		await snap("flight%d" % i)
	for b in L: Beasts.gone(b)

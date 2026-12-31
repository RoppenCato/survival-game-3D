extends Bot
## The smokes of a village over a while, from one place: a picture every few seconds.  sh tools/run.sh water=home bot=smoke_look out=C:/folder [every=4 n=6 hour=18]
func play() -> void:
	Play.S.day.t = float(main.args.get("hour", 18.0))
	await tp(352.0, 140.0, 384.0, 95.0)
	await secs(2.0)
	for i in int(main.args.get("n", 6)):
		await secs(float(main.args.get("every", 4.0)))
		await pic("t%d" % i, {"dist": 6.0, "pitch": -0.12})

extends RefCounted
func run(s: Node, _w: String) -> void:
	var C: Dictionary = Main.it.hero.fig.S.clips
	print("CLIPS ", C.keys())
	for n in ["row", "leap", "sit", "helm", "steer"]:
		if C.has(n): print(n, " ", C[n].dur if "dur" in C[n] else C[n])

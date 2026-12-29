class_name RaidDress
extends RefCounted
## The shapes of what is taken from a guarded place and has no model of its own: made of logs and boards.

const SILVER := "c4c8ce"
const GOLD := "c49a45"

## Its foot at 0. null: it has a model.
static func shape(k: String) -> Node3D:
	var W := RaidWall.Wood.new()
	match k:
		"cross":
			W.board(Vector3(0, 0.05, 0), Vector3(0.15, 0.05, 0.10), Basis.IDENTITY, RaidWall.tone(1))
			W.board(Vector3(0, 0.50, 0), Vector3(0.040, 0.42, 0.020), Basis.IDENTITY, Color(SILVER))
			W.board(Vector3(0, 0.66, 0), Vector3(0.235, 0.040, 0.019), Basis.IDENTITY, Color(SILVER))
			for p: Vector2 in [Vector2(0, 0.93), Vector2(-0.24, 0.66), Vector2(0.24, 0.66)]: W.board(Vector3(p.x, p.y, 0), Vector3(0.062, 0.062, 0.022), Basis.IDENTITY, Color(SILVER).darkened(0.12))
			for s: float in [-1.0, 1.0]:
				W.board(Vector3(0, 0.66, s * 0.024), Vector3(0.055, 0.055, 0.012), Basis(Vector3.BACK, PI / 4.0), Color(GOLD))
				W.board(Vector3(0, 0.40, s * 0.021), Vector3(0.018, 0.20, 0.004), Basis.IDENTITY, Color(GOLD))
		"bale":
			var c := [Color("7c3a34"), Color("3f5a78"), Color("d8c9a4"), Color("5f7a4c")]
			for i in 3:
				var x := (i - 1) * 0.27
				W.log(Vector3(x, 0.17, -0.42), Vector3(x, 0.17, 0.42), 0.155, 0.155, c[i], 0.0, 10)
			for i in 2: W.log(Vector3((i - 0.5) * 0.27, 0.42, -0.40), Vector3((i - 0.5) * 0.27, 0.42, 0.40), 0.155, 0.155, c[(i + 3) % 4], 0.0, 10)
			for z: float in [-0.22, 0.22]:
				W.board(Vector3(0, 0.30, z), Vector3(0.44, 0.012, 0.03), Basis.IDENTITY, RaidWall.tone(1))
		"ham":
			W.log(Vector3(-0.42, 0.62, 0), Vector3(0.42, 0.62, 0), 0.028, 0.028, RaidWall.tone(2), 0.0, 6)
			for i in 4:
				var x := -0.30 + i * 0.20
				W.log(Vector3(x, 0.61, 0), Vector3(x, 0.44, 0.01), 0.012, 0.012, Color("cbb68a"), 0.0, 5)
				W.log(Vector3(x, 0.45, 0.0), Vector3(x + 0.01, 0.24, 0.02), 0.045, 0.100, Color("7a3f2c"), 0.0, 9)
				W.log(Vector3(x + 0.01, 0.24, 0.02), Vector3(x + 0.01, 0.12, 0.02), 0.100, 0.045, Color("6b3526"), 0.04, 9)
		"book":
			W.board(Vector3(0, 0.05, 0), Vector3(0.15, 0.045, 0.20), Basis.IDENTITY, Color("6a2a22"))
			W.board(Vector3(0.006, 0.05, 0), Vector3(0.146, 0.032, 0.196), Basis.IDENTITY, Color("e6d8b4"))
			for p: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]: W.board(Vector3(p.x * 0.125, 0.10, p.y * 0.175), Vector3(0.026, 0.006, 0.026), Basis.IDENTITY, Color(SILVER))
			W.board(Vector3(0, 0.101, 0), Vector3(0.035, 0.007, 0.035), Basis(Vector3.UP, PI / 4.0), Color(GOLD))
		"purse":      # leather, drawn together, and three coins beside it
			var c := Color("6d4527")
			W.log(Vector3(0, 0.0, 0), Vector3(0.004, 0.035, 0), 0.052, 0.068, c, 0.0, 12)
			W.log(Vector3(0.004, 0.035, 0), Vector3(0.006, 0.085, 0), 0.068, 0.030, c, 0.0, 12)
			W.log(Vector3(0.006, 0.085, 0), Vector3(0.006, 0.096, 0), 0.026, 0.024, Color("d2b98a"), 0.0, 10)
			W.log(Vector3(0.006, 0.096, 0), Vector3(0.010, 0.128, 0.004), 0.024, 0.046, c.lightened(0.08), 0.0, 9)
			for q: Vector3 in [Vector3(0.10, 0.0, 0.03), Vector3(0.128, 0.006, 0.045), Vector3(0.075, 0.0, 0.085)]: W.log(q, q + Vector3(0.001, 0.005, 0.001), 0.019, 0.019, Color(SILVER), 0.0, 12)
		"chalice":      # what a poor church has on its altar: a cup, and the dish for the bread; as high over the floor as the altar is
			var a := 0.915
			for q: Array in [[0.0, 0.012, 0.060, 0.056], [0.012, 0.055, 0.050, 0.014], [0.055, 0.075, 0.024, 0.024], [0.075, 0.105, 0.014, 0.020], [0.105, 0.150, 0.026, 0.062], [0.150, 0.195, 0.062, 0.068]]: W.log(Vector3(0, a + q[0], 0), Vector3(0, a + q[1], 0), q[2], q[3], Color(SILVER), 0.0, 16)
			W.log(Vector3(0, a + 0.158, 0), Vector3(0, a + 0.166, 0), 0.067, 0.068, Color(GOLD), 0.0, 16)
			W.log(Vector3(0.04, a, 0.21), Vector3(0.04, a + 0.012, 0.21), 0.070, 0.098, Color(SILVER), 0.0, 18)
			W.log(Vector3(0.04, a + 0.012, 0.21), Vector3(0.04, a + 0.013, 0.21), 0.072, 0.060, Color(SILVER).darkened(0.12), 0.0, 18)
		"box":
			W.board(Vector3(0, 0.12, 0), Vector3(0.22, 0.12, 0.14), Basis.IDENTITY, RaidWall.tone(1))
			W.board(Vector3(0, 0.25, 0), Vector3(0.24, 0.02, 0.16), Basis.IDENTITY, RaidWall.tone(2))
		"hatch":
			for i in 5: W.board(Vector3(-0.36 + i * 0.18, 0.025, 0), Vector3(0.086, 0.025, 0.42), Basis.IDENTITY, RaidWall.tone(i))
			for z: float in [-0.26, 0.26]: W.board(Vector3(0, 0.058, z), Vector3(0.44, 0.014, 0.05), Basis.IDENTITY, RaidWall.tone(1))
			W.log(Vector3(0.30, 0.09, -0.08), Vector3(0.30, 0.09, 0.08), 0.018, 0.018, Color("3a3a3e"), 0.0, 6)
		_: return null
	var i := MeshInstance3D.new()
	i.mesh = W.mesh()
	i.material_override = Main.it.things.mats.held
	return i

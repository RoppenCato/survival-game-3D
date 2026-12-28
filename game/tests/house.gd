class_name House
## Houses laid by their numbers, for the tests and the pictures: rows of [piece, x, y, z, turn], in the order they can stand.

const W := 2.8
const H := PI / 2

static func _over(X: float, Z: float, r: int) -> float:
	var y := -9.0
	for i in range(-r, r + 1):
		for j in range(-r, r + 1): y = maxf(y, Land.height(X + i, Z + j))
	return y

## The browser version's tools/demo_house.js: two floors wide, three deep, with what belongs in it.
static func small(X: float, Z: float) -> Array:
	var y := -9.0
	for i in range(-3, 4):
		for j in range(-4, 5): y = maxf(y, Land.height(X + i, Z + j))
	y += 0.16
	var L := []
	var P := func(k: String, x: float, h: float, z: float, a := 0.0): L.append([k, X + x, y + h, Z + z, a])
	for x in [-1, 1]:
		for z in [-2, 0, 2]: P.call("floor", x, 0, z)
	P.call("door", -1, 0, 3)
	P.call("window", 1, 0, 3)
	P.call("daub", -1, 0, -3)
	P.call("daub", 1, 0, -3)
	for s in [-1, 1]:
		for z in [-2, 0, 2]: P.call("window" if z == 0 and s == 1 else "daub", 2 * s, 0, z, H)
	for z in [-3, 3]:
		P.call("gable", 1, W, z, 0)
		P.call("gable", -1, W, z, PI)
	P.call("post", 0, 0, -1)
	P.call("postS", 0, W, -1)
	for z in [-2, 0, 2]: P.call("beam", 0, W + 2, z, H)
	for z in [-2, 0, 2]:
		P.call("roof", 1, W, z, H)
		P.call("roof", -1, W, z, -H)
		P.call("ridge", 0, W + 2, z, H)
	P.call("bed", 1.3, 0, -1.9, 0)
	P.call("table", 1.1, 0, 1.6, H)
	P.call("chest", -1.4, 0, -2.4, 0)
	P.call("barrel", -1.5, 0, -0.6, 0)
	P.call("hearth", 1.5, -0.12, 6, 0)
	for i in 3: P.call("fence", -3 + i * 2, -0.16, 9, 0)
	return L

## Six hundred pieces: a hall of three storeys, twelve sides long and wide, for measuring.
static func great(X: float, Z: float) -> Array:
	var y := _over(X, Z, 13) + 0.1
	var L := []
	for i in 12:
		for j in 12: L.append(["found", X - 11 + i * 2, y if (i + j) else y, Z - 11 + j * 2, 0.0])
	L.sort_custom(func(a, b): return Land.height(a[1], a[3]) > Land.height(b[1], b[3]))
	for s in 3:
		for i in 12:
			for q in [[X - 11 + i * 2, Z - 12, 0.0], [X - 11 + i * 2, Z + 12, 0.0], [X - 12, Z - 11 + i * 2, H], [X + 12, Z - 11 + i * 2, H]]: L.append(["window" if i % 4 == 2 else "wall" if s else "daub", q[0], y + s * W, q[1], q[2]])
	for i in 12:
		for j in range(-1, 5): L.append(["post", X - 11 + i * 2, y, Z - 8 + j * 4, 0.0])
	for j in 12:
		for i in [0, 11, 1, 10, 2, 9]:
			for s in 2: L.append(["floor", X - 11 + i * 2, y + W * (s + 1), Z - 11 + j * 2, 0.0])
	for i in 12:
		for r in 3:
			L.append(["roof", X - 11 + i * 2, y + 3 * W + r * 2, Z + 11 - r * 2, 0.0])
			L.append(["roof", X - 11 + i * 2, y + 3 * W + r * 2, Z - 11 + r * 2, PI])
	for i in 12:
		for q in [[X - 15 + i * 2, Z + 17], [X - 15 + i * 2, Z - 17]]: L.append(["fence", q[0], Land.height(q[0], q[1]), q[1], 0.0])
	return L

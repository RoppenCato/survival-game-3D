class_name FishShape
extends RefCounted
## The bodies of the fish, made by rule out of rows of numbers: how high and how broad each is from nose to tail, its colours, what it is marked with, its fins. The same body swims under the water
## (a coarse one, moved in shaders/fish.gdshaderinc), is held up in both hands and stands painted in the book. One long: the nose at z 0.5, the end of the tail at -0.5, its back up. The rod is here too.
## True Nordic fish in their true shapes; the colours a little cleaner than life, as all else in the game.
##
## top, low, wide: [how far from the nose (0) to the root of the tail (1), how much], over, under and beside the line through it. back, side, belly: colours. mark: what is laid over them (_mark).
## fins: [top or low, from, to, how high at three places, how far it leans back, colour, spines]. tail: [how it ends: fork 1, straight 0, round -1; half its height; how long; colour]. eye: [from the nose, height, how large, colour].

const BODY := 0.845          ## so much of the length is the body, the rest is the tail

const KIND := {
	"perch": {"top": [[0, .010], [.07, .050], [.18, .098], [.34, .140], [.55, .118], [.80, .054], [1, .034]], "low": [[0, .016], [.07, .046], [.20, .098], [.40, .124], [.60, .104], [.82, .046], [1, .032]], "wide": [[0, .010], [.08, .040], [.24, .068], [.45, .064], [.75, .030], [1, .012]],
		"back": "44502a", "side": "a9a552", "belly": "efe9d2", "mark": "bars", "silver": 0.35, "eye": [.105, .030, .021, "d79a2c"], "mouth": [.085, -.012],
		"fins": [["top", .27, .56, [.105, .120, .020], .05, "6f7a5e", 11], ["top", .60, .80, [.030, .078, .020], .05, "8b8d55", 0], ["low", .66, .80, [.075, .060, .015], .05, "d1481f", 0], ["low", .31, .37, [.090, .070, .010], .09, "d1481f", 0]], "tail": [.45, .110, 1.0, "cf4b22"], "arm": "c8a24a"},
	"herring": {"top": [[0, .006], [.08, .040], [.25, .080], [.45, .092], [.70, .062], [.90, .030], [1, .024]], "low": [[0, .014], [.08, .048], [.25, .096], [.45, .108], [.68, .076], [.90, .030], [1, .024]], "wide": [[0, .008], [.10, .030], [.30, .046], [.55, .042], [.85, .016], [1, .008]],
		"back": "214a63", "side": "bfd2d6", "belly": "f2f4ee", "mark": "scales", "silver": 1.0, "eye": [.085, .014, .024, "d9d9c0"], "mouth": [.055, -.008],
		"fins": [["top", .44, .58, [.072, .050, .010], .05, "8fa3a4", 0], ["low", .74, .88, [.030, .020, .008], .03, "b9c4c0", 0], ["low", .50, .54, [.040, .030, .008], .05, "c5cfca", 0]], "tail": [1.0, .118, 1.0, "7f9497"], "arm": "a9b8b6"},
	"cod": {"top": [[0, .014], [.08, .062], [.20, .100], [.36, .116], [.58, .088], [.82, .040], [1, .024]], "low": [[0, .022], [.08, .062], [.22, .112], [.40, .124], [.60, .082], [.82, .036], [1, .022]], "wide": [[0, .020], [.10, .062], [.24, .084], [.42, .078], [.70, .040], [1, .012]],
		"back": "5f5534", "side": "94864f", "belly": "efe9da", "mark": "marbled", "silver": 0.2, "eye": [.120, .042, .022, "b9a45a"], "mouth": [.120, -.026], "beard": [.075, "a8976a"],
		"fins": [["top", .29, .43, [.085, .080, .010], .06, "776c43", 0], ["top", .46, .66, [.070, .050, .010], .05, "776c43", 0], ["top", .70, .86, [.055, .045, .010], .04, "776c43", 0], ["low", .50, .68, [.060, .050, .010], .05, "a69a72", 0], ["low", .72, .86, [.050, .040, .010], .04, "a69a72", 0], ["low", .23, .27, [.050, .040, .010], .07, "b3a77e", 0]],
		"tail": [.10, .090, .95, "6d6340"], "arm": "8d8053"},
	"pike": {"top": [[0, .008], [.06, .020], [.14, .030], [.22, .054], [.36, .072], [.62, .074], [.80, .060], [.93, .034], [1, .030]], "low": [[0, .014], [.06, .024], [.14, .036], [.24, .062], [.40, .080], [.62, .076], [.80, .056], [.93, .032], [1, .029]], "wide": [[0, .024], [.06, .034], [.14, .032], [.24, .050], [.44, .058], [.70, .042], [.92, .016], [1, .010]],
		"back": "3b4722", "side": "76833a", "belly": "f0ead0", "mark": "flecks", "silver": 0.25, "eye": [.150, .020, .016, "e0b23a"], "mouth": [.130, -.004],
		"fins": [["top", .76, .92, [.050, .085, .030], .06, "9a6233", 0], ["low", .77, .92, [.045, .080, .030], .06, "a96a36", 0], ["low", .52, .57, [.060, .045, .010], .06, "b07a42", 0]], "tail": [.70, .110, 1.0, "96602f"], "arm": "a87a44"},
	"flounder": {"flat": true, "top": [[0, .010], [.10, .026], [.35, .034], [.70, .022], [1, .012]], "low": [[0, .008], [.10, .014], [.35, .018], [.70, .012], [1, .008]], "wide": [[0, .012], [.07, .070], [.18, .122], [.38, .166], [.58, .152], [.80, .082], [.93, .040], [1, .036]],
		"back": "675f3c", "side": "675f3c", "belly": "efe8d9", "mark": "sand", "silver": 0.1, "eye": [.090, .026, .017, "c9a040"], "mouth": [.040, 0.0],
		"fins": [["rim", .10, .93, [.026, .062, .016], .02, "7d7146", 0]], "tail": [-.6, .072, 1.0, "746641"], "arm": "7d7146"},
	"turbot": {"flat": true, "top": [[0, .010], [.10, .030], [.35, .040], [.70, .026], [1, .012]], "low": [[0, .008], [.10, .016], [.35, .020], [.70, .014], [1, .008]], "wide": [[0, .026], [.05, .150], [.13, .254], [.27, .345], [.44, .385], [.61, .352], [.77, .240], [.89, .112], [.96, .058], [1, .050]],
		"back": "a38e62", "side": "a38e62", "belly": "f1ebdd", "mark": "knobs", "knobs": 46, "silver": 0.1, "eye": [.110, .030, .014, "c9a040"], "mouth": [.040, 0.0],
		"fins": [["rim", .05, .94, [.044, .070, .024], .02, "b19c6d", 0]], "tail": [-.8, .092, .80, "a08a5c"], "arm": "b19c6d"},
	"garfish": {"top": [[0, .003], [.14, .005], [.20, .018], [.32, .028], [.60, .030], [.85, .020], [1, .012]], "low": [[0, .004], [.14, .007], [.20, .020], [.32, .034], [.60, .036], [.85, .021], [1, .012]], "wide": [[0, .003], [.14, .006], [.21, .015], [.35, .021], [.70, .018], [1, .007]],
		"back": "1f6a5c", "side": "b7d3cf", "belly": "f0f4ee", "mark": "scales", "silver": 1.0, "eye": [.205, .006, .012, "e3e2c6"], "mouth": [.180, 0.0],
		"fins": [["top", .72, .93, [.050, .026, .012], .03, "4d7f74", 0], ["low", .69, .92, [.052, .026, .012], .03, "8fb0a8", 0], ["low", .56, .59, [.026, .020, .008], .04, "a9bfb8", 0]], "tail": [1.0, .070, .70, "3f7468"], "arm": "8fb0a8"},
	"whitefish": {"top": [[0, .010], [.08, .044], [.24, .088], [.44, .104], [.66, .078], [.88, .036], [1, .030]], "low": [[0, .008], [.08, .040], [.24, .092], [.44, .108], [.66, .078], [.88, .035], [1, .030]], "wide": [[0, .010], [.10, .036], [.28, .054], [.48, .052], [.78, .026], [1, .010]],
		"back": "57655c", "side": "c6cdc3", "belly": "f5f4ec", "mark": "scales", "silver": 0.95, "eye": [.080, .014, .019, "d9d6bd"], "mouth": [.040, -.014],
		"fins": [["top", .40, .52, [.092, .066, .012], .06, "7c867c", 0], ["top", .81, .84, [.026, .022, .010], .04, "7c867c", 0], ["low", .70, .80, [.054, .038, .010], .05, "a7ada1", 0], ["low", .46, .50, [.056, .042, .010], .06, "a7ada1", 0]], "tail": [.95, .122, 1.0, "727c72"], "arm": "a7ada1"},
	"eel": {"top": [[0, .006], [.05, .018], [.12, .026], [.30, .030], [.70, .026], [1, .010]], "low": [[0, .008], [.05, .020], [.12, .028], [.30, .033], [.70, .027], [1, .010]], "wide": [[0, .008], [.05, .018], [.12, .024], [.30, .027], [.70, .019], [1, .004]], "body": 0.97,
		"back": "33331f", "side": "5e5a32", "belly": "e0cf92", "mark": "", "silver": 0.5, "eye": [.045, .008, .0065, "c08a2a"], "mouth": [.050, -.006],
		"fins": [["top", .28, .99, [.012, .022, .012], .004, "3f3c24", 0], ["low", .42, .99, [.012, .020, .012], .004, "8d8150", 0]], "tail": [-1.0, .020, .30, "3f3c24"], "arm": "4c482a"},
	"trout": {"top": [[0, .012], [.08, .048], [.22, .092], [.42, .108], [.65, .082], [.88, .042], [1, .038]], "low": [[0, .016], [.08, .052], [.22, .100], [.42, .112], [.66, .082], [.88, .040], [1, .036]], "wide": [[0, .014], [.09, .042], [.26, .060], [.45, .058], [.75, .032], [1, .013]],
		"back": "5a4f24", "side": "c09b45", "belly": "f3e7bd", "mark": "dots", "silver": 0.45, "eye": [.095, .026, .017, "d3b056"], "mouth": [.110, -.014],
		"fins": [["top", .40, .54, [.088, .070, .015], .05, "8a7a42", 0], ["top", .80, .84, [.030, .026, .010], .04, "b0672f", 0], ["low", .70, .80, [.070, .050, .010], .05, "b58d48", 0], ["low", .46, .51, [.060, .045, .010], .06, "c79a4e", 0]], "tail": [.10, .112, .95, "8f7940"], "arm": "c79a4e"},
	"salmon": {"top": [[0, .010], [.08, .042], [.22, .086], [.42, .104], [.65, .080], [.88, .036], [1, .030]], "low": [[0, .014], [.08, .050], [.22, .098], [.42, .112], [.66, .080], [.88, .035], [1, .030]], "wide": [[0, .012], [.09, .040], [.26, .062], [.45, .060], [.75, .031], [1, .010]],
		"back": "2c4650", "side": "b9c5c5", "belly": "f4f4ec", "mark": "few", "silver": 1.0, "eye": [.085, .022, .013, "d8d3b4"], "mouth": [.095, -.012],
		"fins": [["top", .42, .55, [.078, .058, .012], .05, "5e7075", 0], ["top", .81, .84, [.026, .022, .010], .04, "5e7075", 0], ["low", .72, .81, [.060, .042, .010], .05, "b4bcb6", 0], ["low", .48, .52, [.052, .040, .010], .06, "bcc4be", 0]], "tail": [.42, .122, .95, "4c6068"], "arm": "8d9a9b"},
	"char": {"top": [[0, .012], [.08, .046], [.22, .088], [.42, .102], [.65, .078], [.88, .036], [1, .031]], "low": [[0, .016], [.08, .050], [.22, .096], [.42, .108], [.66, .078], [.88, .035], [1, .030]], "wide": [[0, .013], [.09, .041], [.26, .059], [.45, .056], [.75, .030], [1, .011]],
		"back": "2f4038", "side": "6d7a58", "belly": "dd6a30", "mark": "pale", "silver": 0.35, "eye": [.092, .024, .016, "d3b056"], "mouth": [.105, -.014],
		"fins": [["top", .40, .53, [.082, .062, .012], .05, "5b6248", 0], ["top", .80, .84, [.026, .022, .010], .04, "5b6248", 0], ["low", .70, .80, [.068, .048, .010], .05, "e07a3c", 0], ["low", .46, .51, [.062, .046, .010], .06, "e07a3c", 0]], "tail": [.55, .112, .95, "6b5a3c"], "arm": "e07a3c"},
	"burbot": {"top": [[0, .012], [.06, .034], [.16, .058], [.30, .066], [.55, .056], [.82, .034], [1, .016]], "low": [[0, .016], [.06, .036], [.16, .064], [.30, .078], [.55, .058], [.82, .034], [1, .016]], "wide": [[0, .026], [.06, .060], [.16, .074], [.30, .062], [.60, .038], [1, .008]],
		"back": "4a3f24", "side": "8a7638", "belly": "eadfb8", "mark": "marbled", "silver": 0.3, "eye": [.080, .034, .012, "c79a3a"], "mouth": [.085, -.018], "beard": [.060, "9a8650"],
		"fins": [["top", .34, .42, [.044, .036, .010], .03, "6b5c30", 0], ["top", .46, .97, [.036, .046, .030], .02, "6b5c30", 0], ["low", .48, .97, [.032, .042, .028], .02, "96834c", 0], ["low", .22, .25, [.040, .034, .006], .05, "a8955c", 0]], "tail": [-1.0, .056, .70, "6b5c30"], "arm": "8a7638"},
	"ling": {"top": [[0, .010], [.06, .034], [.15, .052], [.30, .058], [.60, .046], [.85, .028], [1, .015]], "low": [[0, .016], [.06, .036], [.15, .056], [.30, .064], [.60, .047], [.85, .028], [1, .015]], "wide": [[0, .018], [.06, .042], [.16, .050], [.32, .046], [.65, .030], [1, .008]],
		"back": "5a5038", "side": "9c9068", "belly": "ece6d2", "mark": "", "silver": 0.45, "eye": [.080, .026, .012, "c9b46a"], "mouth": [.085, -.014], "beard": [.055, "a89a72"],
		"fins": [["top", .28, .36, [.044, .034, .010], .03, "6e6446", 0], ["top", .40, .97, [.034, .040, .026], .02, "6e6446", 0], ["low", .50, .97, [.030, .036, .024], .02, "a49a76", 0], ["low", .19, .22, [.044, .034, .006], .05, "a49a76", 0]], "tail": [-.8, .048, .75, "6e6446"], "arm": "8c8058"}}

static var _made := {}

## The body of a kind; `rough`: for under the water.
static func mesh(kind: String, rough := false) -> ArrayMesh:
	var k := kind + ("." if rough else "")
	if not _made.has(k) and _due.has(k):
		WorkerThreadPool.wait_for_task_completion(_due[k][0])
		_made[k] = _due[k][1][0]
		_due.erase(k)
	if not _made.has(k): _made[k] = _body(KIND.get(kind, KIND.perch), rough)
	return _made[k]

static var _due := {}
## The fine one takes up to a twentieth of a second to make: begun beside the game as soon as he has the hook, so that it is there when he is held up.
static func ahead(kind: String) -> void:
	if _made.has(kind) or _due.has(kind): return
	var o := []
	_due[kind] = [WorkerThreadPool.add_task(func() -> void: o.append(_body(KIND.get(kind, KIND.perch), false))), o]

## So much along a line of [where, how much], softly.
static func along(L: Array, t: float) -> float:
	for i in L.size() - 1:
		if t <= float(L[i + 1][0]):
			var a: Array = L[i]
			var b: Array = L[i + 1]
			var p: Array = L[maxi(i - 1, 0)]
			var n: Array = L[mini(i + 2, L.size() - 1)]
			var w := maxf(1e-4, float(b[0]) - float(a[0]))
			var u := clampf((t - float(a[0])) / w, 0.0, 1.0)
			var ma := (float(b[1]) - float(p[1])) / maxf(1e-4, float(b[0]) - float(p[0])) * w
			var mb := (float(n[1]) - float(a[1])) / maxf(1e-4, float(n[0]) - float(a[0])) * w
			var u2 := u * u
			var u3 := u2 * u
			return maxf(0.0, float(a[1]) * (2 * u3 - 3 * u2 + 1) + ma * (u3 - 2 * u2 + u) + float(b[1]) * (3 * u2 - 2 * u3) + mb * (u3 - u2))
	return float(L[-1][1])

static func _hash(x: float, y: float) -> float: return fposmod(sin(x * 127.1 + y * 311.7) * 43758.547, 1.0)

## A soft noise on the skin.
static func _noise(x: float, y: float) -> float:
	var i := floorf(x)
	var j := floorf(y)
	var u := smoothstep(0.0, 1.0, x - i)
	var v := smoothstep(0.0, 1.0, y - j)
	return lerpf(lerpf(_hash(i, j), _hash(i + 1, j), u), lerpf(_hash(i, j + 1), _hash(i + 1, j + 1), u), v)

## Round spots strewn over the skin: how far inside one it is, 0 to 1.
static func _spots(x: float, y: float, r: float, few: float) -> float:
	var o := 0.0
	for i: int in [-1, 0, 1]:
		for j: int in [-1, 0, 1]:
			var a := floorf(x) + i
			var b := floorf(y) + j
			if _hash(a + 7.3, b + 1.9) < few: continue
			var d := Vector2(a + 0.2 + 0.6 * _hash(a, b) - x, b + 0.2 + 0.6 * _hash(b + 3.0, a) - y).length()
			o = maxf(o, 1.0 - smoothstep(r * 0.7, r, d))
	return o

## What is laid over its colours. t: from nose to tail; v: from the belly (-1) to the back (1); s: along the skin, in lengths of the fish.
static func _mark(m: String, c: Color, t: float, v: float, s: float, K: Dictionary) -> Color:
	var dark := Color(K.back).darkened(0.35)
	match m:
		"bars":
			var x := t * 8.4 + 0.18 * sin(v * 3.0) + 0.25 * (_noise(t * 9.0, v * 2.0) - 0.5)
			var on := 1.0 - smoothstep(0.13, 0.27, absf(fposmod(x, 1.0) - 0.5))
			c = c.lerp(dark, on * smoothstep(-0.62, -0.05, v) * smoothstep(0.20, 0.27, t) * (1.0 - smoothstep(0.93, 1.0, t)) * 0.82)
		"flecks":      # pale flecks in rows along it
			var on := _spots(t * 26.0, s * 34.0, 0.44, 0.22) * smoothstep(-0.65, -0.35, v) * (1.0 - smoothstep(0.55, 0.85, v)) * smoothstep(0.17, 0.24, t)
			c = c.lerp(Color("ddd897"), on * 0.85)
		"marbled": c = c.lerp(dark, smoothstep(0.50, 0.68, _noise(t * 17.0, s * 26.0) * 0.6 + _noise(t * 39.0, s * 55.0) * 0.4) * smoothstep(-0.55, 0.0, v) * 0.75)
		"sand":
			c = c.lerp(dark, smoothstep(0.50, 0.70, _noise(t * 11.0, s * 12.0) * 0.6 + _noise(t * 29.0, s * 31.0) * 0.4) * 0.65 * smoothstep(0.0, 0.2, v))
			c = c.lerp(Color("c9792e"), _spots(t * 8.0, s * 11.0, 0.24, 0.45) * smoothstep(0.1, 0.3, v))
		"knobs":      # the sand itself: fine grains, darker and paler, and a few soft clouds
			var on := smoothstep(0.0, 0.2, v)
			c = c.lerp(dark, smoothstep(0.52, 0.75, _noise(t * 7.0, s * 6.5)) * 0.30 * on)
			c = c.lerp(Color("4f4128"), _spots(t * 23.0, s * 21.0, 0.36, 0.40) * 0.55 * on)
			c = c.lerp(Color("e6d8ae"), _spots(t * 20.0 + 5.0, s * 18.0 + 3.0, 0.34, 0.45) * 0.48 * on)
		"dots":
			c = c.lerp(Color("2b2416"), _spots(t * 19.0, s * 27.0, 0.33, 0.42) * smoothstep(-0.25, 0.1, v) * 0.9)
			c = c.lerp(Color("c23a1e"), _spots(t * 13.0 + 4.0, s * 17.0 + 2.0, 0.27, 0.62) * smoothstep(-0.40, -0.1, v) * (1.0 - smoothstep(0.25, 0.5, v)) * 0.95)
		"few": c = c.lerp(Color("26302f"), _spots(t * 15.0, s * 21.0, 0.24, 0.68) * smoothstep(0.05, 0.3, v) * 0.85)
		"pale": c = c.lerp(Color("e9dfae"), _spots(t * 20.0, s * 27.0, 0.30, 0.40) * smoothstep(-0.30, 0.0, v) * 0.8)
		"scales": c = c.lightened(0.10 * _hash(floorf(t * 44.0), floorf(s * 60.0))).darkened(0.06 * _hash(floorf(t * 44.0) + 3.0, floorf(s * 60.0)))
	return c

class Flesh:
	var p := PackedVector3Array()
	var c := PackedByteArray()
	var ix := PackedInt32Array()
	func v(at: Vector3, col: Color, shine := 0.0) -> int:
		p.append(at)
		c.append_array([int(clampf(col.r, 0.0, 1.0) * 255.0), int(clampf(col.g, 0.0, 1.0) * 255.0), int(clampf(col.b, 0.0, 1.0) * 255.0), int(clampf(shine, 0.0, 1.0) * 255.0)])
		return p.size() - 1
	func quad(a: int, b: int, d: int, e: int) -> void: ix.append_array([a, b, d, b, e, d])
	func mesh() -> ArrayMesh:
		var n := PackedVector3Array()
		n.resize(p.size())
		for i in range(0, ix.size(), 3):
			var w := (p[ix[i + 2]] - p[ix[i]]).cross(p[ix[i + 1]] - p[ix[i]])
			for j in 3: n[ix[i + j]] += w
		for i in n.size(): n[i] = n[i].normalized() if n[i].length_squared() > 1e-16 else Vector3.UP
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = p
		a[Mesh.ARRAY_NORMAL] = n
		a[Mesh.ARRAY_CUSTOM0] = c
		a[Mesh.ARRAY_INDEX] = ix
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
		return m

static func _body(K: Dictionary, rough: bool) -> ArrayMesh:
	var s := Flesh.new()
	var N := 18 if rough else 64
	var flat: bool = K.has("flat")
	var M := 10 if rough else 60 if flat else 30
	if flat and not rough: N = 80      # what it is marked with lies on its broad side: finer there
	var B: float = K.get("body", BODY)
	var back := Color(K.back)
	var side := Color(K.side)
	var belly := Color(K.belly)
	var silver: float = K.silver
	for i in N + 1:
		var t := pow(i / float(N), 1.15)      # finer at the head
		var top := along(K.top, t)
		var low := along(K.low, t)
		var wide := along(K.wide, t)
		for j in M:
			var a := j / float(M) * TAU
			if flat and not rough:      # as many over its back as at its rims
				var u := fposmod(j * 2.0 / M, 1.0)
				a = lerpf(u * PI, acos(1.0 - 2.0 * u), 0.8) + (PI if j * 2 >= M else 0.0)
			var x := cos(a)
			var y := sin(a)
			var at := Vector3(signf(x) * pow(absf(x), 0.92) * wide, (y * top if y > 0.0 else y * low), 0.5 - t * B)
			var v := y
			var sk := x * wide if flat else y * (top if y > 0.0 else low)
			var c := belly.lerp(side, smoothstep(-0.72, -0.30, v)).lerp(back, smoothstep(0.15, 0.80, v))
			if flat: c = belly.lerp(back, smoothstep(-0.25, -0.02, v))
			c = _mark(K.mark, c, t, v, sk, K)
			if t < 0.22 and not flat: c = c.lerp(side.lerp(back, 0.45), 0.35 * (1.0 - smoothstep(0.15, 0.22, t)) * smoothstep(-0.5, 0.2, v))
			s.v(at, c, silver * (1.0 - smoothstep(0.25, 0.8, v)))
	for i in N:
		for j in M:
			var a := i * M + j
			var b := i * M + (j + 1) % M
			s.quad(a, a + M, b, b + M)
	var o := s.v(Vector3(0, (along(K.top, 1.0) - along(K.low, 1.0)) * 0.5, 0.5 - B - 0.004), side)      # shut behind
	for j in M: s.ix.append_array([N * M + j, o, N * M + (j + 1) % M])
	for f: Array in K.fins: _fin(s, K, f, B, rough)
	_tail(s, K, B, rough)
	_arms(s, K, B, flat)
	if not rough:
		if K.has("knobs"): _knobs(s, K, B)
		_eyes(s, K, B, flat)
		_lines(s, K, B, flat)
	return s.mesh()

## A fin on its back or its belly, or the rim of a flat one: up from the skin, leaning back, with its rays; `spines`: a perch's first, each ray standing over the skin between them.
static func _fin(s: Flesh, K: Dictionary, f: Array, B: float, rough: bool) -> void:
	var n := 6 if rough else int(f[6]) * 2 if int(f[6]) > 0 else 16
	var col := Color(f[5])
	var sides := [1.0, -1.0] if f[0] == "rim" else [1.0]
	var belly: bool = f[0] == "low" and float(f[2]) - float(f[1]) < 0.09      # the pair under its belly
	if belly: sides = [1.0, -1.0]
	for e: float in sides:
		var was := []
		for i in n + 1:
			var u := i / float(n)
			var t := lerpf(f[1], f[2], u)
			var H: Array = f[3]
			var h := lerpf(H[0], H[1], u * 2.0) if u < 0.5 else lerpf(H[1], H[2], u * 2.0 - 1.0)
			if u < 0.10: h *= smoothstep(0.0, 0.10, u) * 0.6 + 0.4
			if int(f[6]) > 0: h *= 1.0 if i % 2 == 0 else 0.80
			var z := 0.5 - t * B
			var base: Vector3
			var up: Vector3
			match f[0]:
				"top":
					base = Vector3(0, along(K.top, t) * 0.93, z)
					up = Vector3(0, 1, 0)
				"rim":
					base = Vector3(e * along(K.wide, t) * 0.96, 0.004, z)
					up = Vector3(e, -0.06, 0)
				_:
					base = Vector3(0, -along(K.low, t) * 0.93, z)
					up = Vector3(0, -1, 0)
					if belly:
						base.x = e * along(K.wide, t) * 0.35
						up = Vector3(e * 0.45, -0.9, 0).normalized()
			var ray := 0.16 if i % 2 else 0.0
			var L := []
			for r: float in [0.0, 0.5, 1.0]:
				var at := base + up * h * r + Vector3(0, 0, -float(f[4]) * r)
				L.append(s.v(at, col.darkened(ray + 0.10 * (1.0 - r)).lightened(0.10 * r)))
			if was:
				for r in 2: s.quad(was[r], was[r + 1], L[r], L[r + 1])
			was = L

static func _tail(s: Flesh, K: Dictionary, B: float, rough: bool) -> void:
	var T: Array = K.tail
	var n := 6 if rough else 20
	var col := Color(T[3])
	var long := (1.0 - B) * float(T[2])
	var z0 := 0.5 - B
	var top := along(K.top, 1.0)
	var low := along(K.low, 1.0)
	var flat: bool = K.has("flat")
	var wide := along(K.wide, 1.0)
	var was := []
	for i in n + 1:
		var u := i / float(n) * 2.0 - 1.0      # from its lower tip to its upper
		var far := long * (lerpf(1.0, 0.45 + 0.55 * absf(u), float(T[0])) if float(T[0]) > 0.0 else 1.0 + float(T[0]) * 0.55 * u * u)
		var root := Vector3(0, lerpf(-low, top, (u + 1.0) / 2.0) * 0.9, z0 + 0.012)
		var tip := Vector3(0, u * float(T[1]) * (1.0 - 0.10 * (1.0 - absf(u))), z0 - far)
		if flat:
			root = Vector3(u * wide * 0.9, 0.002, z0 + 0.012)
			tip = Vector3(u * float(T[1]), 0.0, z0 - far)
		var L := []
		for r: float in [0.0, 0.35, 0.72, 1.0]:
			var at := root.lerp(tip, r)
			if not flat: at.y = lerpf(root.y, tip.y, pow(r, 0.8))
			L.append(s.v(at, col.darkened(0.15 if i % 2 else 0.0).lerp(Color(K.side), (1.0 - r) * 0.45).darkened(0.18 * smoothstep(0.7, 1.0, r))))
		if was:
			for r in 3: s.quad(was[r], was[r + 1], L[r], L[r + 1])
		was = L

## The pair behind its gills, folded a little out from its sides.
static func _arms(s: Flesh, K: Dictionary, B: float, flat: bool) -> void:
	var col := Color(K.arm)
	var t := 0.265 if not K.has("body") else 0.13
	var h := along(K.low, t) + along(K.top, t)
	var w := along(K.wide, t)
	for e: float in ([1.0] if flat else [1.0, -1.0]):
		var a := Vector3(e * w * 0.90, -along(K.low, t) * 0.36, 0.5 - t * B)
		if flat: a = Vector3(0.02, along(K.top, t) * 0.95, 0.5 - t * B)
		var was := []
		for i in 6:
			var u := i / 5.0
			var out := Vector3(e * (0.20 + 0.12 * u), lerpf(0.22, -0.55, u), -1.0).normalized() if not flat else Vector3(lerpf(-0.4, 0.5, u), 0.30, -1.0).normalized()
			var far := h * (0.62 - 0.42 * absf(u - 0.35)) if not flat else 0.09
			var L := [s.v(a + Vector3(0, lerpf(0.012, -0.012, u), 0), col.darkened(0.15)), s.v(a + out * far * 0.6, col.darkened(0.12 if i % 2 else 0.0)), s.v(a + out * far, col.lightened(0.10))]
			if was:
				for r in 2: s.quad(was[r], was[r + 1], L[r], L[r + 1])
			was = L

## Where the skin is, so far along and so high (height over the line), and a hair outside it.
static func _on(K: Dictionary, B: float, t: float, y: float, e: float, off := 0.0) -> Vector3:
	var h := along(K.top, t) if y > 0.0 else along(K.low, t)
	var q := clampf(y / maxf(h, 1e-4), -0.98, 0.98)
	return Vector3(e * (along(K.wide, t) * pow(1.0 - q * q, 0.46) + off), y, 0.5 - t * B)

## The bony knobs on a turbot's upper side, instead of scales.
static func _knobs(s: Flesh, K: Dictionary, B: float) -> void:
	var c := Color("d9c795")
	for i in int(K.knobs):
		var t := 0.17 + 0.74 * fposmod(i * 0.618, 1.0)
		var x := sin(i * 2.4) * (0.15 + 0.70 * _hash(i, 4.0))
		var w := along(K.wide, t)
		var at := Vector3(x * w, along(K.top, t) * pow(1.0 - pow(absf(x), 2.17), 0.5), 0.5 - t * B)
		var r := 0.0065 + 0.0045 * _hash(i, 9.0)
		var top := s.v(at + Vector3(0, r * 1.1, 0), c, 0.2)
		var was := -1
		var first := -1
		for j in 6:
			var a := j / 6.0 * TAU
			var q := s.v(at + Vector3(cos(a) * r, -0.002, sin(a) * r), c.darkened(0.34))
			if was < 0: first = q
			else: s.ix.append_array([was, top, q])
			was = q
		s.ix.append_array([was, top, first])

static func _eyes(s: Flesh, K: Dictionary, B: float, flat: bool) -> void:
	var E: Array = K.eye
	for e: float in [1.0, -1.0]:
		var at := _on(K, B, E[0], E[1], e)
		var out := Vector3(e, 0.12, 0.18).normalized()
		if flat:
			at = Vector3(e * 0.030 + 0.012, along(K.top, E[0]) * 0.80, 0.5 - (float(E[0]) + 0.03 * e) * B)
			out = Vector3(e * 0.25, 1, 0).normalized()
		var x := out.cross(Vector3.UP if not flat else Vector3.BACK).normalized()
		var y := x.cross(out)
		var r: float = E[2]
		var was := []
		for i in 5:      # rim, gold, the pupil
			var q: float = [1.08, 0.98, 0.56, 0.50, 0.0][i]
			var c: Color = [Color("2a261c"), Color(E[3]), Color(E[3]).lightened(0.15), Color("0c0b0a"), Color("0c0b0a")][i]
			var L := []
			for j in 14:
				var a := j / 14.0 * TAU
				L.append(s.v(at + (x * cos(a) + y * sin(a)) * r * q + out * r * (0.10 + 0.42 * (1.0 - q * q)), c, 0.6 if i in [1, 2] else 0.3))
			if was:
				for j in 14: s.quad(was[j], L[j], was[(j + 1) % 14], L[(j + 1) % 14])
			was = L
		var g := at + out * r * 0.60 + y * r * 0.30 + x * r * 0.16      # the light in it
		s.ix.append_array([s.v(g + y * r * 0.16, Color("f4f1e2"), 1.0), s.v(g + x * r * 0.15, Color("f4f1e2"), 1.0), s.v(g - x * r * 0.15, Color("f4f1e2"), 1.0)])

## Its mouth and the edge of its gills, thin and dark on the skin; and a cod's one hair of beard.
static func _lines(s: Flesh, K: Dictionary, B: float, flat: bool) -> void:
	var dark := Color("2b2217")
	if flat: return
	var strip := func(L: Array, e: float, thick_: float) -> void:
		var was := []
		for i in L.size():
			var th := thick_ * (1.0 - 0.75 * absf(i / float(L.size() - 1) * 2.0 - 1.0))
			var q: Vector2 = L[i]
			var n: Vector2 = (L[mini(i + 1, L.size() - 1)] - L[maxi(i - 1, 0)]).orthogonal().normalized() * th
			var r := [s.v(_on(K, B, clampf(q.x + n.x, 0.0, 1.0), q.y + n.y, e, 0.0016), dark), s.v(_on(K, B, clampf(q.x - n.x, 0.0, 1.0), q.y - n.y, e, 0.0016), dark)]
			if was: s.quad(was[0], was[1], r[0], r[1])
			was = r
	for e: float in [1.0, -1.0]:
		var m: Array = K.mouth
		var L := []
		for i in 9:
			var u := i / 8.0
			L.append(Vector2(0.004 + float(m[0]) * u, float(m[1]) * (0.35 + 0.65 * u) - 0.004 * sin(u * PI)))
		strip.call(L, e, 0.0032)
		var g := 0.215 if not K.has("body") else 0.115
		var G := []
		for i in 11:
			var u := i / 10.0
			G.append(Vector2(g + 0.030 * sin(u * PI), lerpf(along(K.top, g) * 0.62, -along(K.low, g) * 0.80, u)))
		strip.call(G, e, 0.0045)
	if K.has("beard"):
		var t: float = K.beard[0]
		var a := Vector3(0, -along(K.low, t) * 0.95, 0.5 - t * B)
		var c := Color(K.beard[1])
		s.ix.append_array([s.v(a + Vector3(0.004, 0, 0), c), s.v(a + Vector3(-0.004, 0, 0.004), c), s.v(a + Vector3(0, -0.040, -0.022), c)])

# ---------------------------------------------------------------- what he fishes with

const ROD := 2.62            ## from his hand to its tip; the butt goes 24 cm the other way
const BUTT := 0.24

## Where the rod is, so far from the hand, before it bends (metres to the side, the rod's own).
static func _grown(y: float) -> Vector2:
	var u := maxf(0.0, y) / ROD
	return Vector2(sin(u * 5.1) * 0.010 + sin(u * 11.0) * 0.004, cos(u * 4.3) * 0.009 - 0.009) * smoothstep(0.05, 0.4, u)

static func thick(y: float) -> float: return lerpf(0.0140, 0.0034, pow(clampf((y + BUTT) / (ROD + BUTT), 0.0, 1.0), 0.80))

## A cut hazel, as straight as one finds them, thinner to its tip, its bark on; bast wound round the grip and where the line is bound.
static func rod() -> ArrayMesh:
	if _made.has("rod"): return _made.rod
	var s := Flesh.new()
	var N := 72
	var M := 8
	for i in N + 1:
		var y := lerpf(-BUTT, ROD, 1.0 - pow(1.0 - i / float(N), 1.5))      # closer together toward the tip, where it bends
		var o := _grown(y)
		var r := thick(y)
		var bark := Color("7a5b3c").lerp(Color("a3835a"), 0.55 * _noise(y * 7.0, 1.0)).lerp(Color("b99768"), 0.5 * clampf(y / ROD, 0.0, 1.0))
		if _hash(floorf(y * 5.3), 2.0) > 0.72 and absf(fposmod(y * 5.3, 1.0) - 0.5) < 0.16:      # a knot, where a twig was cut
			r *= 1.30
			bark = bark.lerp(Color("d8bd8c"), 0.35)
		if y > -0.10 and y < 0.16 or y > 0.34 and y < 0.40 or y > ROD - 0.05:
			r *= 1.32
			bark = Color("cdb98c") if int((y + 1.0) * 90.0) % 2 == 0 else Color("a48f62")
		if y > ROD - 0.012 or i == 0: bark = Color("d8bd8c")
		for j in M:
			var a := j / float(M) * TAU
			s.v(Vector3(o.x + cos(a) * r, y, o.y + sin(a) * r), bark.darkened(0.06 * _hash(i, j)))
	for i in N:
		for j in M:
			var a := i * M + j
			var b := i * M + (j + 1) % M
			s.quad(a, b, a + M, b + M)
	var o0 := s.v(Vector3(0, -BUTT, 0), Color("e0c794"))
	for j in M: s.ix.append_array([j, o0, (j + 1) % M])
	_made.rod = s.mesh()
	return _made.rod

## Where a point of the rod is when it is bent: `by` points the way it goes (x and z, the rod's own measure) and is as long as the angle its tip has turned. The same sum as in the shader (thing.gdshaderinc, BENDS).
static func bent(y: float, by: Vector3) -> Vector3:
	var u := clampf(y / ROD, 0.0, 1.0)
	var o := _grown(y)
	var th := Vector2(by.x, by.z).length()
	if th < 1e-4 or u <= 0.0: return Vector3(o.x, y, o.y)
	var d := Vector2(by.x, by.z) / th
	var k := lerpf(2.4, 1.15, clampf(th / 1.5, 0.0, 1.0))
	var s := 0.0
	var c := 0.0
	for i in 10:
		var q := th * pow((i + 0.5) * 0.1 * u, k)
		s += sin(q)
		c += cos(q)
	var a := th * pow(u, k)
	var t := o.dot(d)
	var at := o + d * (s * 0.1 * ROD * u + t * (cos(a) - 1.0))
	return Vector3(at.x, y + (c * 0.1 - 1.0) * ROD * u - t * sin(a), at.y)

## The bend that a pull toward `to` (a way in the world) gives a rod that lies as T: as much as it pulls (radians its tip turns), but no farther than the pull's own way.
static func bends(T: Transform3D, to: Vector3, much: float) -> Vector3:
	var own := (T.basis.orthonormalized().inverse() * to).normalized()
	var flat := Vector3(own.x, 0, own.z)
	if flat.length() < 1e-3: return Vector3.ZERO
	return flat.normalized() * minf(much, acos(clampf(own.y, -1.0, 1.0)) * 0.96)

## How hard a fish pulls at a rod, by its weight: a herring 0.3, a perch of a pound half, a pike of three kilos one.
static func pulls(kilos: float) -> float: return clampf(0.27 + 0.40 * log(1.0 + kilos) / log(2.0) * 0.92, 0.27, 1.3)

## A piece of cork-bark with a goose quill through it, its top reddened with ochre: 22 cm, its water line at nought.
static func bob() -> ArrayMesh:
	if _made.has("bob"): return _made.bob
	var s := Flesh.new()
	var L := [[-.075, .003, "e8e2cf"], [-.045, .005, "e8e2cf"], [-.040, .016, "8a6a45"], [-.020, .030, "9a7850"], [.004, .034, "a58258"], [.026, .027, "b8482a"], [.040, .013, "b8482a"], [.044, .006, "c9502e"], [.085, .005, "f2ecda"], [.118, .004, "f2ecda"], [.120, .0055, "c9402a"], [.150, .004, "c9402a"], [.152, .0, "c9402a"]]
	var M := 10
	for r: Array in L:
		for j in M:
			var a := j / float(M) * TAU
			s.v(Vector3(cos(a) * float(r[1]), r[0], sin(a) * float(r[1])), Color(r[2]))
	for i in L.size() - 1:
		for j in M:
			var a := i * M + j
			var b := i * M + (j + 1) % M
			s.quad(a, b, a + M, b + M)
	_made.bob = s.mesh()
	return _made.bob

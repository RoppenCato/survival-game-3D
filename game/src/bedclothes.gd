class_name Bedclothes
extends RefCounted
## What lies over one who sleeps: a blanket of wool or a fell, from his breast over his feet and down over the sides of the bed (Angus, GD, 2027-01-01, of Floyd's beds in the south: they lay there in their boots
## with nothing over them). It is skinned to his hips and his chest as a garment is (coverWool and coverFell in armoury.glb, tools/sculpt/armoury.py), so it is as long as he is, a child's for a child, and
## lifts as he breathes; it comes over him where he lies, once he lies still, and is gone in the moment he rises: it never goes through the air with him. What he wears under it is pressed flat by the figures'
## shader (`abed`), so that no coat and no knee comes through, neither through this nor through the fur of a made bed. Which cover a bed has goes by where the bed stands: it is the bed's, not the man's.
##   Bedclothes.over(fig, bed, dt, made)   each time one who lies is posed          Bedclothes.off(fig)   whoever does not

const HEM := 1.335            ## how far from his soles it reaches, as it was cut (COVER_HEM in tools/sculpt/armoury.py)
const SPINE := 1.30           ## the bone it hangs on up there, in a grown man
const STILL := 0.45           ## so long he lies before it is over him: by then his arms have come down
const COMES := 0.35           ## and so long it takes to come
## The shades (mine): of wool more undyed, brown and grey than red and blue; the fells are sheep, wolf, bear and deer.
const WOOL := ["linen", "walnut", "slate", "madder", "linen", "woad", "walnut", "moss"]
const FELL := ["d9cdb5", "948c80", "6a5040", "8d7358"]
const BEAR := "7c6051"        ## the fur of a made bed (bedV): over the sleeper lies the same, drawn up

var part: MeshInstance3D
var name := ""
var lain := 0.0
var bed := Vector2.INF
var awake := {}               ## his head as it is with open eyes
var aside: Array[Node3D] = []      ## what he held or had hanging on him: a shield lay on top of his blanket

## Two in a bed keep their arms to themselves (Norman's)
const CLOSE := {"R": {"p": Vector3(-0.15, 0.86, 0.01), "y": Vector3(0.6, -0.8, 0), "x": Vector3(-0.8, -0.6, -0.1), "k": 8.0, "e": Vector3(-0.25, -1, -0.1)},
	"L": {"p": Vector3(0.15, 0.86, 0.01), "y": Vector3(-0.6, -0.8, 0), "x": Vector3(-0.8, 0.6, -0.1), "k": 8.0, "e": Vector3(0.25, -1, -0.1)}}

## Whether this is a bed with a fur and pillows, asked once of each.
static func made(b: Dictionary) -> bool:
	if not b.has("made"):
		b.made = false
		for i in Things.count("bedV"):
			var at := Things.xf(Things.index("bedV", i)).origin
			if absf(at.x - b.x) < 1.3 and absf(at.z - b.z) < 1.3 and absf(at.y - b.y) < 1.2: b.made = true
	return b.made

## The beds built into Skuggaby's houses (bunk() in tools/sculpt/cold_inside.py): broad, a place on either side, a hide lying ready at the foot. They came without a word of how high one lies, and whoever had one
## to himself lay at its edge. This is what else one has to know of such a bed: the middle of it, the other place in it (where it stands among Village.beds) and how long it is; nothing for any other bed.
const LONG := {"cold_rowhouse_1": 2.35, "cold_rowhouse_2": 2.65, "cold_rowhouse_3": 2.05, "cold_rockhouse": 2.5, "cold_weaver": 2.4, "cold_home": 2.4, "cold_trollhome": 3.1}
static func bunk(b: Dictionary) -> Dictionary:
	if b.has("bunk"): return b.bunk
	b.bunk = {}
	if b.has("h") or b.get("hide") or made(b) or not Village.beds.has(b): return b.bunk
	b.bunk = {"x": b.x, "z": b.z, "other": -1, "l": 2.4, "house": "", "asked": -99.0, "alone": true}
	for i in Village.beds.size():
		var o: Dictionary = Village.beds[i]
		if is_same(o, b) or absf(o.y - b.y) > 0.1 or absf(angle_difference(o.a, b.a)) > 0.1 or Vector2(o.x - b.x, o.z - b.z).length() > 0.8: continue
		b.bunk.merge({"x": (b.x + o.x) / 2.0, "z": (b.z + o.z) / 2.0, "other": i}, true)
	var least := 8.0
	for n: String in LONG:
		for i in Things.count(n):
			var off: float = Things.xf(Things.index(n, i)).origin.distance_to(Vector3(b.x, b.y, b.z))
			if off < least:
				least = off
				b.bunk.l = LONG[n]
				b.bunk.house = n
	return b.bunk

## Whether the other place in it is nobody's (asked every few seconds: who sleeps where changes with the evening).
static func alone(b: Dictionary) -> bool:
	var k := bunk(b)
	if k.is_empty() or k.other < 0: return true
	if absf(Play.now - k.asked) > 5.0:
		k.asked = Play.now
		k.alone = not Folk._places.any(func(p: Folk.Place) -> bool: return p.laid and p.who.any(func(q: Folk.Soul) -> bool: return q.bed != null and is_same(q.bed.bed, Village.beds[k.other])))
	return k.alone

## How one lies in a bed of the villages: p where his soles are and tilt, for Man and for Hero.fixed. a: which way his feet point; high: how high over it he lies on straw, a bench or a hide (a child's back is
## not so thick: it lies lower on straw and on the floor); in a made bed he is half sunk with his head up on the pillow, and the fur is drawn up over him. Short ones lie with the head where a grown one's is.
static func place(b: Dictionary, a: float, high: float, tall := 1.0) -> Dictionary:
	var grown := tall > 0.85
	if b.get("k") == "bedC":      # the carved bed he builds himself: nothing is asked of it here and nothing noted in it, for it is kept in the save as it is
		return {"p": Vector3(b.x + sin(a) * 0.9, b.y + Keeps.BED_HIGH - 0.16, b.z + cos(a) * 0.9), "tilt": -PI / 2.0 + 0.16, "made": true, "R": Hero.LIE.R, "L": Hero.LIE.L}
	var in_fur := made(b)
	var k := bunk(b.get("of", b))
	if k:
		var own := not b.has("of") and alone(b)
		var to: float = 1.8 * tall + 0.18 - k.l / 2.0      # so that the middle of his head is on the pillow
		return {"p": Vector3((k.x if own else b.x) + sin(a) * to, b.y + 0.55, (k.z if own else b.z) + cos(a) * to), "tilt": -PI / 2.0 + 0.045, "made": false, "bunk": true,
			"R": Hero.LIE.R if own else CLOSE.R, "L": Hero.LIE.L if own else CLOSE.L}
	if high < 0.4 or b.get("hide"): high -= 0.15 * (1.0 - tall)
	elif not grown: high += 0.03      # on a bench its cover came out under the seat
	var long := 0.9 if grown else 0.9 * tall if b.get("hide") else 1.8 * tall - 0.88
	return {"p": Vector3(b.x + sin(a) * long, b.y + (high if not in_fur else 0.33 if grown else 0.42), b.z + cos(a) * long), "tilt": -PI / 2.0 + (0.0 if not in_fur else (0.22 if b.has("of") else 0.16) if grown else (0.33 if b.has("of") else 0.26) / (1.8 * tall - 0.12)), "made": in_fur,      # one alone has his head between the pillows, two have each their own under it
		"R": CLOSE.R if b.has("of") else Hero.LIE.R, "L": CLOSE.L if b.has("of") else Hero.LIE.L}

static func over(f: Fig, b: Dictionary, dt: float, in_fur := false) -> void:
	var c := f.cover
	if c == null:
		c = Bedclothes.new()
		f.cover = c
	for w: String in f.held: if w != "head": c.lays_by(f.held[w])
	if c.lain > STILL + COMES and c.bed == Vector2(b.x, b.z): return
	if c.lain > 0.0 and c.bed != Vector2(b.x, b.z): off(f)      # out of one bed into another
	if c.lain == 0.0:
		c.bed = Vector2(b.x, b.z)
		c._choose(f, b, in_fur)
		for n: String in f.parts:
			if n.begins_with("head_") and not n.ends_with("_hair"):
				c.awake[n] = (f.parts[n] as MeshInstance3D).mesh
				(f.parts[n] as MeshInstance3D).mesh = Fig.shut(c.awake[n])
	c.lain += dt if f.global_position.distance_squared_to(Fig.eye) < 900.0 else 9.0
	var k := clampf((c.lain - STILL) / COMES, 0.0, 1.0)
	if c.part == null: return
	c.part.visible = k > 0.0
	c.part.set_instance_shader_parameter("melt", 1.0 - k)
	if k > 0.6: c._press(f, HEM + (f.S.whole[f.S.at.Spine2].origin.y - SPINE if f.S.at.has("Spine2") else 0.0))

## What he held or had hanging on him is out of the bed until he rises.
func lays_by(it: Node3D) -> void:
	if it == null or not it.visible: return
	it.visible = false
	aside.append(it)

static func off(f: Fig) -> void:
	var c := f.cover
	if c == null or c.lain == 0.0: return
	c.lain = 0.0
	for n: String in c.awake: if f.parts.has(n): (f.parts[n] as MeshInstance3D).mesh = c.awake[n]
	c.awake.clear()
	for it: Variant in c.aside: if is_instance_valid(it): it.visible = true
	c.aside.clear()
	if c.part: c.part.visible = false
	c._press(f, 0.0)

func _choose(f: Fig, b: Dictionary, in_fur: bool) -> void:
	var its: Dictionary = b.get("of", b)      # two in one bed lie under the same
	var i := hash(Vector2i(roundi(float(its.x) * 7.0), roundi(float(its.z) * 7.0)))
	var fell: bool = in_fur or bunk(its) or i % 5 < (4 if b.get("hide") else 2)
	var n := "coverFell" if fell else "coverWool"
	if name != n and name != "":
		f.parts[name].queue_free()
		f.parts.erase(name)
	name = n
	part = f.parts[n] if f.parts.has(n) else f.put_on(n)
	if part == null: return
	part.visible = false
	part.visibility_range_end = 60.0      # a town asleep: nobody looks into a bed from further off
	f.tint(n, Color(BEAR if in_fur else FELL[i / 5 % FELL.size()]) if fell else Garb.colour(WOOL[i / 5 % WOOL.size()]).lerp(Color("85765f"), 0.22))      # a blanket is washed and slept in for years

func _press(f: Fig, hem: float) -> void:
	for n: String in f.parts: if n != name: (f.parts[n] as MeshInstance3D).set_instance_shader_parameter("abed", hem)

class_name Butcher
extends Smith
## The butcher at his home (src/crafts.gd): a man like Arnor, who lives there and goes about his day by src/hird_home.gd, neither sails nor fights.

var talk := 0
const LOOK := {"wear": ["head_butcher", "head_butcher_hair", "shirtBroad", "shirtBroad_trim", "forearms", "apronHide", "apronHide_trim", "trousers", "boots"],
	"tint": {"shirtBroad": Color("d6c8a8"), "shirtBroad_trim": Color("d9ccae"), "trousers": Color("6a5a4a")}}      ## Bruce's (docs/state/models.md)

func start() -> void:
	name = "Butcher"
	fig = Fig.person(LOOK)
	add_child(fig)
	visible = false
	at = ""

## He is there from the day he comes; where nobody sees him, in the middle of his day.
func tick(dt: float) -> void:
	if not Crafts.lives("butcher") or HirdHome.stone() == Vector2.INF:
		visible = false
		d = 99.0
		return
	if at == "":
		var s := HirdHome.stone()
		var q: Variant = Village.free_spot(s.x, s.y, 2.0, 4.0, 16)
		if q == null: q = {"x": s.x + 2.0, "z": s.y}
		go("home", {"x": q.x, "z": q.z, "yaw": atan2(s.x - q.x, s.y - q.z)})
	var h: Hero = Main.it.hero
	d = Vector2(h.p.x - x, h.p.z - z).length()
	visible = d < 170.0
	if d > 90.0: return
	position = Vector3(x, y, z)
	rotation.y = yaw
	if HirdHome.lives.has(HirdHome.BUTCHER): return HirdHome.shown(HirdHome.BUTCHER, dt)
	_stand(dt, d < NEAR)

func _stand(dt: float, near: bool) -> void:
	var h: Hero = Main.it.hero
	var speaks: bool = Play.talk != null and Play.talk.who == Crafts.name_("butcher")
	var o := {"far": d > Man.NEAR, "sit": false}
	if near or speaks: o.who = h.p + Vector3(0, 1.55, 0)
	if speaks: o.talk = "says"
	Man.worker(self, dt, h, o)

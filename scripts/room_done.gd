extends Node2D

const UI := preload("res://scripts/ui.gd")
const Rooms := preload("res://scripts/rooms.gd")
const Star := preload("res://scripts/star.gd")


func _ready() -> void:
	var vp := get_viewport_rect().size
	UI.setup(vp)
	var rid: String = Game.room_id
	var r := Rooms.room(rid)
	var first: bool = not (r["badge"] in Game.badges)
	if first:
		Game.add_booster("hammer", 3)
	Game.claim_room(rid)
	UI.room(self, vp, rid)
	_confetti(vp)
	var top := minf(UI.S(380), vp.y - UI.S(450))
	UI.sheet(self, vp, top)
	for s in 3:
		var star := Star.new()
		star.radius = UI.S(46) if s == 1 else UI.S(33)
		star.position = Vector2(vp.x / 2.0 + (s - 1) * UI.S(86), top - UI.S(12) + (0.0 if s == 1 else UI.S(14)))
		star.scale = Vector2.ZERO
		add_child(star)
		create_tween().tween_property(star, "scale", Vector2.ONE, 0.5).set_delay(0.25 + s * 0.22) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Game.buzz(150)
	UI.place_label(self, UI.fl("%s complete!" % r["name"], UI.S(32), UI.CORAL), Rect2(0, top + UI.S(56), vp.x, UI.S(44)), HORIZONTAL_ALIGNMENT_CENTER)
	var n: int = r["items"].size()
	UI.place_label(self, UI.label("%d of %d items placed. Lovely work." % [n, n], UI.S(14), UI.MUTED), Rect2(0, top + UI.S(100), vp.x, UI.S(22)), HORIZONTAL_ALIGNMENT_CENTER)
	var mx := UI.S(20)
	var gap := UI.S(10)
	var cw := (vp.x - mx * 2.0 - gap * 2.0) / 3.0
	var rewards := [
		["+%d ★" % r["bonus"], "Bonus stars", "Spend them next"],
		["3", "Free booster", "3 Hammers"],
		[String(r["badge"]).split(" ")[0], "Room badge", "Added to Home"],
	]
	for i in 3:
		var c := Panel.new()
		c.size = Vector2(cw, UI.S(96))
		c.position = Vector2(mx + i * (cw + gap), top + UI.S(136))
		c.add_theme_stylebox_override("panel", UI.soft(UI.CREAM, UI.S(20), 6.0))
		add_child(c)
		UI.place_label(c, UI.fl(rewards[i][0], UI.S(22), UI.PLUM), Rect2(0, UI.S(10), cw, UI.S(34)), HORIZONTAL_ALIGNMENT_CENTER)
		UI.place_label(c, UI.fl(rewards[i][1], UI.S(14)), Rect2(0, UI.S(48), cw, UI.S(20)), HORIZONTAL_ALIGNMENT_CENTER)
		UI.place_label(c, UI.label(rewards[i][2], UI.S(11), UI.MUTED), Rect2(0, UI.S(68), cw, UI.S(18)), HORIZONTAL_ALIGNMENT_CENTER)
	var nxt_id := ""
	for rr in Rooms.all():
		if not Game.room_complete(rr["id"]):
			nxt_id = rr["id"]
			break
	var ban := Panel.new()
	ban.size = Vector2(vp.x - mx * 2.0, UI.S(66))
	ban.position = Vector2(mx, top + UI.S(246))
	ban.add_theme_stylebox_override("panel", UI.box(Color("#E6F1E8"), int(UI.S(20))))
	add_child(ban)
	if nxt_id != "":
		UI.room_thumb(ban, Rect2(UI.S(12), UI.S(13), UI.S(54), UI.S(40)), nxt_id, not Game.room_unlocked(nxt_id))
		var nr := Rooms.room(nxt_id)
		UI.place_label(ban, UI.fl("Next: %s" % nr["name"], UI.S(16)), Rect2(UI.S(78), UI.S(10), ban.size.x, UI.S(24)))
		var note := "New room, new items to unlock" if Game.room_unlocked(nxt_id) else "Earn %d stars to unlock" % nr["needs"]
		UI.place_label(ban, UI.label(note, UI.S(12), Color("#5B8A67")), Rect2(UI.S(78), UI.S(34), ban.size.x, UI.S(20)))
	else:
		UI.place_label(ban, UI.fl("Every room restored", UI.S(16)), Rect2(UI.S(16), UI.S(10), ban.size.x, UI.S(24)))
		UI.place_label(ban, UI.label("More worlds are on the way", UI.S(12), Color("#5B8A67")), Rect2(UI.S(16), UI.S(34), ban.size.x, UI.S(20)))
	var nb := UI.button("Next room", UI.CORAL, Vector2(vp.x - mx * 2.0, UI.S(70)), UI.S(30))
	nb.position = Vector2(mx, top + UI.S(326))
	nb.pressed.connect(func():
		if nxt_id != "" and Game.room_unlocked(nxt_id):
			Game.room_id = nxt_id
		Game.go("worlds"))
	add_child(nb)
	var stay := UI.link("Stay in room", Vector2(vp.x / 2.0, UI.S(44)), UI.S(16))
	stay.position = Vector2(0, top + UI.S(404))
	stay.pressed.connect(func():
		Game.go("home"))
	add_child(stay)
	var rv := UI.link("Before and after", Vector2(vp.x / 2.0, UI.S(44)), UI.S(16))
	rv.position = Vector2(vp.x / 2.0, top + UI.S(404))
	rv.pressed.connect(func():
		Game.go("reveal"))
	add_child(rv)


func _confetti(vp: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.position = Vector2(vp.x / 2.0, -20)
	p.amount = 60
	p.lifetime = 4.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(vp.x / 2.0, 10)
	p.direction = Vector2(0, 1)
	p.spread = 25.0
	p.initial_velocity_min = 200.0
	p.initial_velocity_max = 420.0
	p.gravity = Vector2(0, 120)
	p.angular_velocity_min = -240.0
	p.angular_velocity_max = 240.0
	p.scale_amount_min = 8.0
	p.scale_amount_max = 14.0
	var g := Gradient.new()
	g.colors = PackedColorArray([Color("#F2B233"), Color("#E8603E"), Color("#5FA8A3"), Color("#B7A3D9"), Color("#EE9AA0")])
	g.offsets = PackedFloat32Array([0.0, 0.25, 0.5, 0.75, 1.0])
	p.color_initial_ramp = g
	add_child(p)
	p.emitting = true


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Game.go("home")

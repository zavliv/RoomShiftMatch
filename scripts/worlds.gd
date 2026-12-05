extends Node2D

const UI := preload("res://scripts/ui.gd")
const Rooms := preload("res://scripts/rooms.gd")


func _ready() -> void:
	var vp := get_viewport_rect().size
	UI.setup(vp)
	UI.backdrop(self, vp)
	UI.title_pill(self, "Worlds", UI.S(16 + 44), UI.S(54))
	UI.star_chip(self, Vector2(vp.x - UI.S(16 + 96), UI.S(54)), Game.balance())
	var cw := vp.x - UI.S(32)
	var card := UI.card(Vector2(cw, UI.S(286)), 26)
	card.position = UI.P(16, 108)
	add_child(card)
	var rooms := Rooms.all()
	var done := 0
	var cur := ""
	for r in rooms:
		if Game.room_complete(r["id"]):
			done += 1
		elif cur == "" and Game.room_unlocked(r["id"]):
			cur = r["id"]
	UI.place_label(card, UI.fl("Cozy Cottage", UI.S(22)), Rect2(UI.S(16), UI.S(12), UI.S(200), UI.S(30)))
	UI.place_label(card, UI.label("%d of %d rooms complete" % [done, rooms.size()], UI.S(13), UI.MUTED), Rect2(UI.S(16), UI.S(42), UI.S(220), UI.S(20)))
	var tag := Panel.new()
	tag.size = Vector2(UI.S(70), UI.S(26))
	tag.position = Vector2(cw - UI.S(86), UI.S(18))
	tag.add_theme_stylebox_override("panel", UI.box(Color("#FCE8C8"), int(UI.S(12))))
	card.add_child(tag)
	UI.place_label(tag, UI.fl("Playing", UI.S(13), UI.CORAL), Rect2(0, 0, UI.S(70), UI.S(26)), HORIZONTAL_ALIGNMENT_CENTER)
	var tr := UI.panel(Vector2(cw - UI.S(32), UI.S(10)), UI.SAND, int(UI.S(5)))
	tr.position = Vector2(UI.S(16), UI.S(74))
	card.add_child(tr)
	var fl := UI.panel(Vector2(maxf(UI.S(10), (cw - UI.S(32)) * float(done) / float(rooms.size())), UI.S(10)), UI.SAGE, int(UI.S(5)))
	fl.position = tr.position
	card.add_child(fl)
	var n := rooms.size()
	var gap := UI.S(6)
	var tw := (cw - UI.S(32) - gap * (n - 1)) / n
	for i in n:
		var r: Dictionary = rooms[i]
		var open := Game.room_unlocked(r["id"])
		var x := UI.S(16) + i * (tw + gap)
		var th := UI.room_thumb(card, Rect2(x, UI.S(98), tw, UI.S(84)), r["id"], not open)
		if r["id"] == cur:
			var rs := UI.box(Color(0, 0, 0, 0), int(UI.S(12)))
			rs.set_border_width_all(int(UI.S(3)))
			rs.border_color = UI.CORAL
			var ring := Panel.new()
			ring.size = th.size
			ring.add_theme_stylebox_override("panel", rs)
			ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
			th.add_child(ring)
		var nm := UI.fl(r["name"].split(" ")[0], UI.S(11), UI.CORAL if r["id"] == cur else UI.MUTED)
		UI.place_label(card, nm, Rect2(x, UI.S(186), tw, UI.S(18)), HORIZONTAL_ALIGNMENT_CENTER)
	var go_name := "Continue %s" % Rooms.room(cur if cur != "" else "living")["name"]
	var go := UI.button(go_name, UI.CORAL, Vector2(cw - UI.S(32), UI.S(56)), UI.S(20))
	go.position = Vector2(UI.S(16), UI.S(214))
	go.pressed.connect(func():
		Game.room_id = cur if cur != "" else "living"
		Game.go("home"))
	card.add_child(go)
	var y := 108.0 + 286.0 + 14.0
	for w in Rooms.WORLDS:
		if w["id"] == "cottage":
			continue
		var p := Panel.new()
		p.size = Vector2(cw, UI.S(96))
		p.position = UI.P(16, y)
		p.add_theme_stylebox_override("panel", UI.soft(UI.CREAM, UI.S(24), 8.0))
		add_child(p)
		var ph := Panel.new()
		ph.size = Vector2(UI.S(76), UI.S(76))
		ph.position = Vector2(UI.S(12), UI.S(10))
		ph.add_theme_stylebox_override("panel", UI.box(Color("#CFE5F5") if w["id"] == "seaside" else Color("#CDE6D3"), int(UI.S(14))))
		p.add_child(ph)
		UI.place_label(p, UI.fl(w["name"], UI.S(18)), Rect2(UI.S(100), UI.S(20), UI.S(200), UI.S(26)))
		UI.place_label(p, UI.label(w["note"], UI.S(12), UI.MUTED), Rect2(UI.S(100), UI.S(48), UI.S(200), UI.S(20)))
		var c2 := Panel.new()
		c2.size = Vector2(UI.S(34), UI.S(34))
		c2.position = Vector2(cw - UI.S(52), UI.S(31))
		c2.add_theme_stylebox_override("panel", UI.box(Color("#E3D8C6"), int(UI.S(17))))
		p.add_child(c2)
		var lk := UI.icon_node("lock", Color("#A99A8A"), UI.S(14))
		lk.position = c2.size / 2.0
		c2.add_child(lk)
		y += 110.0
	UI.nav_bar(self, vp, "Rooms", Callable(self, "_nav"))


func _nav(name: String) -> void:
	Game.go({"Home": "home", "Levels": "map"}.get(name, "home"))


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Game.go("rooms")

extends Node2D

const UI := preload("res://scripts/ui.gd")
const Rooms := preload("res://scripts/rooms.gd")


func _ready() -> void:
	var vp := get_viewport_rect().size
	UI.setup(vp)
	UI.backdrop(self, vp)
	UI.title_pill(self, "Your home", UI.S(16 + 56), UI.S(54))
	UI.star_chip(self, Vector2(vp.x - UI.S(16 + 96), UI.S(54)), Game.balance())
	var y := 108.0
	for r in Rooms.all():
		_row(vp, y, r)
		y += 108.0
	var wl := UI.link("See all worlds", Vector2(vp.x, UI.S(44)), UI.S(16))
	wl.position = Vector2(0, UI.S(y + 4))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		wl.add_theme_color_override(k, UI.TEAL)
	wl.pressed.connect(func():
		Game.go("worlds"))
	add_child(wl)
	UI.nav_bar(self, vp, "Rooms", Callable(self, "_nav"))


func _row(vp: Vector2, y: float, r: Dictionary) -> void:
	var rid: String = r["id"]
	var open := Game.room_unlocked(rid)
	var done := Game.room_complete(rid)
	var p := Panel.new()
	p.size = Vector2(vp.x - UI.S(32), UI.S(96))
	p.position = UI.P(16, y)
	p.add_theme_stylebox_override("panel", UI.soft(UI.CREAM, UI.S(24), 8.0))
	add_child(p)
	UI.room_thumb(p, Rect2(UI.S(10), UI.S(10), UI.S(102), UI.S(76)), rid, not open)
	var n: int = r["items"].size()
	var sub := "%d of %d things restored" % [Game.placed_count(rid), n]
	if done:
		sub = "Fully restored"
	elif not open:
		sub = "Needs %d stars" % r["needs"]
	UI.place_label(p, UI.fl(r["name"], UI.S(18)), Rect2(UI.S(126), UI.S(20), UI.S(160), UI.S(26)))
	UI.place_label(p, UI.label(sub, UI.S(12), UI.MUTED), Rect2(UI.S(126), UI.S(48), UI.S(180), UI.S(20)))
	var cx := p.size.x - UI.S(34)
	var cy := UI.S(48)
	if done:
		var c := Panel.new()
		c.size = Vector2(UI.S(34), UI.S(34))
		c.position = Vector2(cx - UI.S(17), cy - UI.S(17))
		c.add_theme_stylebox_override("panel", UI.box(Color("#9BD6A6"), int(UI.S(17))))
		p.add_child(c)
		var ic := UI.icon_node("check", Color.WHITE, UI.S(16))
		ic.position = c.size / 2.0
		c.add_child(ic)
	elif not open:
		var c2 := Panel.new()
		c2.size = Vector2(UI.S(34), UI.S(34))
		c2.position = Vector2(cx - UI.S(17), cy - UI.S(17))
		c2.add_theme_stylebox_override("panel", UI.box(Color("#E3D8C6"), int(UI.S(17))))
		p.add_child(c2)
		var lk := UI.icon_node("lock", Color("#A99A8A"), UI.S(14))
		lk.position = c2.size / 2.0
		c2.add_child(lk)
	var hit := Button.new()
	hit.flat = true
	hit.size = p.size
	hit.focus_mode = Control.FOCUS_NONE
	hit.pressed.connect(func():
		if open:
			Game.room_id = rid
			Game.go("home"))
	p.add_child(hit)


func _nav(name: String) -> void:
	Game.go({"Home": "home", "Levels": "map"}.get(name, "home"))


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Game.go("home")

extends Node2D

const UI := preload("res://scripts/ui.gd")
const Tile := preload("res://scripts/tile.gd")


func _ready() -> void:
	var vp := get_viewport_rect().size
	UI.setup(vp)
	UI.backdrop(self, vp)
	var back := UI.back_button(vp, UI.P(20, 54))
	back.pressed.connect(func():
		Game.go("home"))
	add_child(back)
	UI.title_pill(self, "Settings", vp.x / 2.0, UI.S(54))
	var rows := [
		["Sound effects", "sound"],
		["Music", "music"],
		["Vibration", "vibration"],
		["Reduce motion", "reduce_motion"],
	]
	var y := 128.0
	for r in rows:
		var key: String = r[1]
		var on: bool = Game.sound if key == "vibration" else Game.get(key)
		if key == "sound":
			on = Game.sfx
		_row(vp, y, r[0])
		var tg := UI.toggle(on, Vector2(vp.x - UI.S(20 + 14 + 52), UI.S(y + 14)), func(v: bool):
			if key == "vibration":
				Game.set_sound(v)
			elif key == "sound":
				Game.set_flag("sfx", v)
			else:
				Game.set_flag(key, v))
		add_child(tg)
		y += 70.0
	_row(vp, y, "Special tiles guide")
	var hb := UI.link("Open", Vector2(UI.S(80), UI.S(58)), UI.S(16))
	hb.position = Vector2(vp.x - UI.S(20 + 80 + 6), UI.S(y))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		hb.add_theme_color_override(k, UI.TEAL)
	hb.pressed.connect(func():
		Game.go("special"))
	add_child(hb)
	y += 70.0
	_row(vp, y, "Reset progress")
	var rb := UI.link("Reset", Vector2(UI.S(80), UI.S(58)), UI.S(16))
	rb.position = Vector2(vp.x - UI.S(20 + 80 + 6), UI.S(y))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		rb.add_theme_color_override(k, Color("#C0392B"))
	rb.pressed.connect(func(): _confirm(vp))
	add_child(rb)
	for i in 3:
		var t := Tile.new()
		t.type = [0, 2, 5][i]
		t.tile_size = UI.S(46)
		t.position = Vector2(vp.x / 2.0 + (i - 1) * UI.S(50), vp.y - UI.S(118))
		t.rotation = deg_to_rad([-8, 0, 7][i])
		add_child(t)
	var v := UI.fl("RoomShift v1.0", UI.S(13), UI.FAINT)
	UI.place_label(self, v, Rect2(0, vp.y - UI.S(84), vp.x, UI.S(22)), HORIZONTAL_ALIGNMENT_CENTER)


func _row(vp: Vector2, y: float, text: String) -> void:
	var p := Panel.new()
	p.size = Vector2(vp.x - UI.S(40), UI.S(58))
	p.position = UI.P(20, y)
	p.add_theme_stylebox_override("panel", UI.soft(UI.CREAM, UI.S(18), 5.0))
	add_child(p)
	UI.place_label(p, UI.fl(text, UI.S(17)), Rect2(UI.S(18), 0, UI.S(220), UI.S(58)))


func _confirm(vp: Vector2) -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.29, 0.23, 0.31, 0.5)
	dim.size = vp
	add_child(dim)
	var w := UI.S(300)
	var c := UI.card(Vector2(w, UI.S(220)), 28)
	c.position = Vector2((vp.x - w) / 2.0, vp.y * 0.36)
	add_child(c)
	UI.place_label(c, UI.fl("Reset progress?", UI.S(24)), Rect2(0, UI.S(20), w, UI.S(34)), HORIZONTAL_ALIGNMENT_CENTER)
	UI.place_label(c, UI.label("All stars and furniture will be lost.", UI.S(13), UI.MUTED), Rect2(0, UI.S(60), w, UI.S(20)), HORIZONTAL_ALIGNMENT_CENTER)
	var yes := UI.button("Reset", UI.CORAL, Vector2(w - UI.S(48), UI.S(54)), UI.S(20))
	yes.position = Vector2(UI.S(24), UI.S(96))
	yes.pressed.connect(func():
		Game.reset_progress()
		Game.go("home"))
	c.add_child(yes)
	var no := UI.link("Cancel", Vector2(w, UI.S(44)), UI.S(16))
	no.position = Vector2(0, UI.S(164))
	no.pressed.connect(func():
		dim.queue_free()
		c.queue_free())
	c.add_child(no)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Game.go("home")

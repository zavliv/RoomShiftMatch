extends Node2D

const UI := preload("res://scripts/ui.gd")
const Tile := preload("res://scripts/tile.gd")


func _ready() -> void:
	var vp := get_viewport_rect().size
	UI.setup(vp)
	UI.backdrop(self, vp)
	var back := UI.back_button(vp, UI.P(16, 54))
	back.pressed.connect(func():
		Game.go("settings"))
	add_child(back)
	UI.title_pill(self, "Special tiles", vp.x / 2.0, UI.S(54))
	var rows := [
		["Ribbon", "Match 4 in a row. Clears a whole row or column.", 4, 1, 2],
		["Burst", "Match an L or T shape. Pops everything in a 5 by 5 area.", 5, 3, 0],
		["Rainbow button", "Match 5 in a row. Swap it with any item to clear all of that kind.", 5, 4, 0],
	]
	var y := 118.0
	for r in rows:
		var p := Panel.new()
		p.size = Vector2(vp.x - UI.S(32), UI.S(138))
		p.position = UI.P(16, y)
		p.add_theme_stylebox_override("panel", UI.soft(UI.CREAM, UI.S(24), 8.0))
		add_child(p)
		for i in r[2]:
			var d := Panel.new()
			d.size = Vector2(UI.S(18), UI.S(18))
			d.position = Vector2(UI.S(18 + i * 21), UI.S(24))
			d.add_theme_stylebox_override("panel", UI.box(Color("#E4687A"), int(UI.S(9))))
			p.add_child(d)
		var ar := UI.fl("→", UI.S(24), UI.FAINT)
		UI.place_label(p, ar, Rect2(p.size.x * 0.46, UI.S(8), UI.S(40), UI.S(50)), HORIZONTAL_ALIGNMENT_CENTER)
		var t := Tile.new()
		t.type = 0
		t.kind = r[3]
		t.tile_size = UI.S(54)
		t.position = Vector2(p.size.x * 0.72, UI.S(34))
		p.add_child(t)
		if r[4] > 0:
			var t2 := Tile.new()
			t2.type = 0
			t2.kind = r[4]
			t2.tile_size = UI.S(54)
			t2.position = Vector2(p.size.x * 0.72 + UI.S(64), UI.S(34))
			p.add_child(t2)
		UI.place_label(p, UI.fl(r[0], UI.S(18)), Rect2(UI.S(18), UI.S(70), p.size.x, UI.S(26)))
		var d2 := UI.label(r[1], UI.S(13), UI.MUTED)
		d2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		UI.place_label(p, d2, Rect2(UI.S(18), UI.S(98), p.size.x - UI.S(36), UI.S(36)), HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
		y += 150.0
	UI.place_label(self, UI.label("Swap two special tiles together for an even bigger effect.", UI.S(13), UI.MUTED), Rect2(UI.S(16), UI.S(y), vp.x - UI.S(32), UI.S(24)), HORIZONTAL_ALIGNMENT_CENTER)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Game.go("settings")

extends Node2D

const UI := preload("res://scripts/ui.gd")

var _left := false


func _ready() -> void:
	var vp := get_viewport_rect().size
	UI.setup(vp)
	UI.room(self, vp, "living", false, true)
	var top := UI.S(470)
	var sh := UI.sheet(self, vp, top)
	var order := [0, 1, 2, 3, 4, 5]
	var rots := [-8, 4, -4, 6, -6, 5]
	var Tile := preload("res://scripts/tile.gd")
	for i in 6:
		var t := Tile.new()
		t.type = order[i]
		t.tile_size = UI.S(58)
		t.position = Vector2(vp.x / 2.0 + (i - 2.5) * UI.S(58), top - UI.S(34))
		t.rotation = deg_to_rad(rots[i])
		t.scale = Vector2.ZERO
		add_child(t)
		var tw := create_tween()
		tw.tween_property(t, "scale", Vector2.ONE, 0.4).set_delay(0.08 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var title := UI.fl("RoomShift", UI.S(58), UI.CORAL)
	UI.place_label(self, title, Rect2(0, top + UI.S(44), vp.x, UI.S(70)), HORIZONTAL_ALIGNMENT_CENTER)
	var tag := UI.label("Match. Restore. Relax.", UI.S(17), UI.MUTED)
	UI.place_label(self, tag, Rect2(0, top + UI.S(118), vp.x, UI.S(26)), HORIZONTAL_ALIGNMENT_CENTER)
	var tw_ := UI.S(200)
	var track := UI.panel(Vector2(tw_, UI.S(14)), UI.SAND, int(UI.S(7)))
	track.position = Vector2((vp.x - tw_) / 2.0, top + UI.S(186))
	add_child(track)
	var fill := UI.panel(Vector2(UI.S(14), UI.S(14)), UI.SAGE, int(UI.S(7)))
	fill.position = track.position
	add_child(fill)
	var ft := create_tween()
	ft.tween_property(fill, "size:x", tw_, 1.8).set_trans(Tween.TRANS_SINE)
	var ld := UI.fl("Loading", UI.S(14), UI.FAINT)
	UI.place_label(self, ld, Rect2(0, top + UI.S(208), vp.x, UI.S(22)), HORIZONTAL_ALIGNMENT_CENTER)
	get_tree().create_timer(2.2).timeout.connect(_next)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_next()


func _next() -> void:
	if _left:
		return
	_left = true
	Game.go("home")

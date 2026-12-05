extends Node2D

const UI := preload("res://scripts/ui.gd")
const Star := preload("res://scripts/star.gd")
const Tile := preload("res://scripts/tile.gd")


func _ready() -> void:
	var vp := get_viewport_rect().size
	UI.setup(vp)
	var level_no: int = Game.current
	var cfg := Game.level(level_no)
	UI.room(self, vp, Game.room_id)
	UI.blur_layer(self, vp, Color(1, 0.97, 0.92, 0.12))
	var w := UI.S(326)
	var h := UI.S(444)
	var c := UI.card(Vector2(w, h), 30)
	c.position = Vector2((vp.x - w) / 2.0, UI.S(200))
	add_child(c)
	var close := UI.close_button(Vector2(w - UI.S(48), UI.S(12)))
	close.pressed.connect(func():
		Game.go(Game.intro_from))
	c.add_child(close)
	UI.place_label(c, UI.fl("Level %d" % level_no, UI.S(30)), Rect2(0, UI.S(34), w, UI.S(42)), HORIZONTAL_ALIGNMENT_CENTER)
	var earned := Game.stars_for(level_no)
	for i in 3:
		var st := Star.new()
		st.radius = UI.S(16) if i == 1 else UI.S(13)
		st.filled = i < earned
		st.position = Vector2(w / 2.0 + (i - 1) * UI.S(40), UI.S(100) - (UI.S(4) if i == 1 else 0.0))
		c.add_child(st)
	UI.place_label(c, UI.label("Collect these to restore the room", UI.S(13), UI.MUTED), Rect2(0, UI.S(128), w, UI.S(20)), HORIZONTAL_ALIGNMENT_CENTER)
	var goals: Array = []
	var need: Dictionary = cfg.get("collect", {})
	for t in need:
		goals.append([t, need[t]])
	if goals.is_empty():
		goals.append([-1, cfg.get("score", 0)])
	var gw := UI.S(98)
	var x0 := (w - (gw * goals.size() + UI.S(12) * (goals.size() - 1))) / 2.0
	for i in goals.size():
		var g: Array = goals[i]
		var p := Panel.new()
		p.size = Vector2(gw, UI.S(100))
		p.position = Vector2(x0 + i * (gw + UI.S(12)), UI.S(160))
		p.add_theme_stylebox_override("panel", UI.soft(Color.WHITE, UI.S(20), 6.0))
		c.add_child(p)
		if g[0] >= 0:
			var icon := TextureRect.new()
			icon.texture = Tile.texture_for(g[0])
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.size = Vector2(UI.S(48), UI.S(48))
			icon.position = Vector2((gw - UI.S(48)) / 2.0, UI.S(10))
			p.add_child(icon)
		else:
			UI.place_label(p, UI.fl("Score", UI.S(14), UI.MUTED), Rect2(0, UI.S(14), gw, UI.S(30)), HORIZONTAL_ALIGNMENT_CENTER)
		UI.place_label(p, UI.fl(str(g[1]), UI.S(22)), Rect2(0, UI.S(62), gw, UI.S(30)), HORIZONTAL_ALIGNMENT_CENTER)
	var mv := Panel.new()
	mv.size = Vector2(UI.S(116), UI.S(44))
	mv.position = Vector2((w - UI.S(116)) / 2.0, UI.S(276))
	mv.add_theme_stylebox_override("panel", UI.box(Color("#F1E4CF"), int(UI.S(22))))
	c.add_child(mv)
	var mn := UI.fl(str(cfg["moves"]), UI.S(24))
	UI.place_label(mv, mn, Rect2(UI.S(18), 0, UI.S(50), UI.S(44)))
	UI.place_label(mv, UI.fl("moves", UI.S(13), UI.MUTED), Rect2(UI.S(58), UI.S(2), UI.S(54), UI.S(44)))
	var start := UI.button("Start", UI.CORAL, Vector2(w - UI.S(52), UI.S(68)), UI.S(30))
	start.position = Vector2(UI.S(26), UI.S(342))
	start.pressed.connect(func():
		Game.go("level"))
	c.add_child(start)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Game.go(Game.intro_from)

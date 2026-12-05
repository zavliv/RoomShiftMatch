extends Node2D

const UI := preload("res://scripts/ui.gd")
const Star := preload("res://scripts/star.gd")
const Tile := preload("res://scripts/tile.gd")

var scroll: ScrollContainer


func _ready() -> void:
	var vp := get_viewport_rect().size
	UI.setup(vp)
	UI.backdrop(self, vp)
	var step := UI.S(96)
	var count := Game.LEVEL_COUNT
	var content_h := count * step + UI.S(180)
	var top := UI.S(100)
	scroll = ScrollContainer.new()
	scroll.position = Vector2(0, top)
	scroll.size = Vector2(vp.x, vp.y - top - UI.S(84))
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	add_child(scroll)
	var content := Control.new()
	content.custom_minimum_size = Vector2(vp.x, content_h)
	scroll.add_child(content)
	var centers: Array = []
	for i in count:
		var y := content_h - UI.S(100) - i * step
		var x := vp.x / 2.0 + (UI.S(70) if i % 2 == 0 else -UI.S(70)) * (1.0 if i % 4 < 2 else -1.0) * 0.0 + (UI.S(72) if (i % 2) == 1 else -UI.S(72))
		centers.append(Vector2(x, y))
	for i in count - 1:
		var seg := Line2D.new()
		seg.width = UI.S(26)
		seg.default_color = Color.WHITE
		seg.begin_cap_mode = Line2D.LINE_CAP_ROUND
		seg.end_cap_mode = Line2D.LINE_CAP_ROUND
		seg.add_point(centers[i])
		seg.add_point(centers[i + 1])
		content.add_child(seg)
	for i in count - 1:
		var a: Vector2 = centers[i]
		var b: Vector2 = centers[i + 1]
		var n := 5
		for k in range(1, n):
			var q := a.lerp(b, float(k) / n)
			var dot := Panel.new()
			dot.size = Vector2(UI.S(6), UI.S(6))
			dot.position = q - dot.size / 2.0
			dot.add_theme_stylebox_override("panel", UI.box(Color("#EFDFC6"), int(UI.S(3))))
			content.add_child(dot)
	for i in count:
		_add_node(content, i + 1, centers[i])
	UI.back_button(vp, UI.P(16, 54))
	var back := UI.back_button(vp, UI.P(16, 54))
	back.pressed.connect(func():
		Game.go("home"))
	add_child(back)
	UI.title_pill(self, "Levels", vp.x / 2.0, UI.S(54))
	UI.star_chip(self, Vector2(vp.x - UI.S(16 + 96), UI.S(54)), Game.balance())
	var tag := UI.fl("Living room", UI.S(14))
	var tw := UI.S(32) + tag.get_theme_font("font").get_string_size("Living room", HORIZONTAL_ALIGNMENT_LEFT, -1, int(UI.S(14))).x
	var tp := Panel.new()
	tp.size = Vector2(tw, UI.S(32))
	tp.position = UI.P(16, 112)
	tp.add_theme_stylebox_override("panel", UI.soft(UI.CREAM, UI.S(16), 4.0))
	add_child(tp)
	UI.place_label(tp, tag, Rect2(0, 0, tw, UI.S(32)), HORIZONTAL_ALIGNMENT_CENTER)
	scroll.position.y = UI.S(150)
	scroll.size.y = vp.y - UI.S(150) - UI.S(84)
	UI.nav_bar(self, vp, "Levels", Callable(self, "_nav"))
	await get_tree().process_frame
	var cur: Vector2 = centers[Game.current - 1]
	scroll.scroll_vertical = int(maxf(0.0, cur.y - scroll.size.y * 0.55))


func _nav(name: String) -> void:
	Game.go({"Home": "home", "Rooms": "rooms"}.get(name, "home"))


func _add_node(parent: Control, level_no: int, center: Vector2) -> void:
	var unlocked := level_no <= Game.unlocked
	var earned := Game.stars_for(level_no)
	var cur := level_no == Game.current and unlocked
	var d := UI.S(84) if cur else UI.S(62)
	var b: Button
	if not unlocked:
		b = UI.button(str(level_no), Color("#E3D8C6"), Vector2(d, d), UI.S(26))
		b.add_theme_color_override("font_color", Color("#A99A8A"))
		b.add_theme_color_override("font_hover_color", Color("#A99A8A"))
		b.add_theme_color_override("font_pressed_color", Color("#A99A8A"))
	elif cur:
		b = UI.button(str(level_no), UI.CORAL, Vector2(d, d), UI.S(38))
	else:
		b = UI.button(str(level_no), UI.SAGE if earned > 0 else UI.CORAL, Vector2(d, d), UI.S(26))
	b.position = center - Vector2(d, d) / 2.0
	if cur:
		var ring := Panel.new()
		ring.size = Vector2(d + UI.S(12), d + UI.S(12))
		ring.position = center - ring.size / 2.0
		ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var rs := UI.box(Color(0, 0, 0, 0), int(ring.size.x / 2.0))
		rs.set_border_width_all(int(UI.S(6)))
		rs.border_color = Color.WHITE
		ring.add_theme_stylebox_override("panel", rs)
		parent.add_child(ring)
		var tag := Panel.new()
		tag.size = Vector2(UI.S(100), UI.S(26))
		tag.position = center + Vector2(-UI.S(50), -d / 2.0 - UI.S(40))
		tag.add_theme_stylebox_override("panel", UI.soft(Color.WHITE, UI.S(12), 3.0))
		parent.add_child(tag)
		UI.place_label(tag, UI.fl("You are here", UI.S(13), UI.CORAL), Rect2(0, 0, UI.S(100), UI.S(26)), HORIZONTAL_ALIGNMENT_CENTER)
	b.pressed.connect(func():
		if unlocked:
			Game.current = level_no
			Game.intro_from = "map"
			Game.go("level_intro")
		else:
			_nudge(b))
	parent.add_child(b)
	if unlocked and earned > 0:
		for s in 3:
			var star := Star.new()
			star.radius = UI.S(9)
			star.filled = s < earned
			star.position = center + Vector2((s - 1) * UI.S(19), d / 2.0 + UI.S(18))
			parent.add_child(star)
	if level_no % 5 == 3:
		var t := Tile.new()
		t.type = level_no % 6
		t.tile_size = UI.S(34)
		t.position = center + Vector2(UI.S(110) if center.x < get_viewport_rect().size.x / 2.0 else -UI.S(110), -UI.S(46))
		t.rotation = deg_to_rad(8)
		parent.add_child(t)


func _nudge(b: Control) -> void:
	var x := b.position.x
	var tw := create_tween()
	tw.tween_property(b, "position:x", x + 10.0, 0.05)
	tw.tween_property(b, "position:x", x - 10.0, 0.08)
	tw.tween_property(b, "position:x", x, 0.05)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Game.go("home")

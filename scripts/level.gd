extends Node2D

const UI := preload("res://scripts/ui.gd")
const Board := preload("res://scripts/board.gd")
const Tile := preload("res://scripts/tile.gd")
const Star := preload("res://scripts/star.gd")
const Rooms := preload("res://scripts/rooms.gd")

const EXTRA_MOVES := 5
const EXTRA_COST := 6

var vp: Vector2
var level_no := 1
var cfg: Dictionary
var board: Control
var hud: Node2D
var bg_nodes: Array = []
var moves_label: Label
var bar_fill: Panel
var bar_w := 0.0
var chips: Control
var stars_marks: Array = []
var ended := false
var paused := false
var coach: Array = []
var badge_labels := {}


func _ready() -> void:
	vp = get_viewport_rect().size
	UI.setup(vp)
	level_no = Game.current
	cfg = Game.level(level_no)
	var before := get_child_count()
	UI.room(self, vp, Game.room_id)
	UI.blur_layer(self, vp)
	for i in range(before, get_child_count()):
		bg_nodes.append(get_child(i))
	hud = Node2D.new()
	add_child(hud)
	_build_hud()
	board = Board.new()
	var bw := Board.COLS * Board.CELL
	board.position = Vector2((vp.x - bw) / 2.0, UI.S(226))
	var frame := UI.panel(Vector2(bw + UI.S(20), Board.ROWS * Board.CELL + UI.S(20)), UI.WOOD, int(UI.S(26)))
	frame.position = board.position - Vector2(UI.S(10), UI.S(10))
	var fs := UI.box(UI.WOOD, int(UI.S(26)))
	fs.shadow_color = Color(0.29, 0.23, 0.31, 0.3)
	fs.shadow_size = int(UI.S(10))
	fs.shadow_offset = Vector2(0, UI.S(6))
	frame.add_theme_stylebox_override("panel", fs)
	hud.add_child(frame)
	board.changed.connect(_refresh)
	board.won.connect(_on_won)
	board.failed.connect(_on_failed)
	board.big_event.connect(_shake)
	board.chain_called.connect(_callout)
	board.hammer_used.connect(func(): _consume("hammer"))
	hud.add_child(board)
	board.setup(cfg)
	_build_boosters(board.position.y + Board.ROWS * Board.CELL + UI.S(54))
	if level_no == 1 and not Game.tutorial_done:
		_tutorial()


func _build_hud() -> void:
	var pause := UI.ic_button(44)
	pause.position = UI.P(16, 54)
	var pi := UI.icon_node("pause", UI.PLUM, UI.S(20))
	pi.position = pause.size / 2.0
	pause.add_child(pi)
	pause.pressed.connect(_pause)
	hud.add_child(pause)
	UI.title_pill(hud, "Level %d" % level_no, vp.x / 2.0, UI.S(56))
	var d := UI.S(62)
	var circle := Panel.new()
	circle.size = Vector2(d, d)
	circle.position = Vector2(vp.x - UI.S(16) - d, UI.S(48))
	var cs := UI.box(UI.TEAL, int(d / 2.0), UI.TEAL_EDGE, int(UI.S(4)))
	cs.shadow_color = Color(0.17, 0.4, 0.39, 0.3)
	cs.shadow_size = int(UI.S(6))
	circle.add_theme_stylebox_override("panel", cs)
	hud.add_child(circle)
	moves_label = UI.fl("", UI.S(26), Color.WHITE)
	UI.place_label(circle, moves_label, Rect2(0, UI.S(6), d, UI.S(30)), HORIZONTAL_ALIGNMENT_CENTER)
	UI.place_label(circle, UI.fl("MOVES", UI.S(9), Color(1, 1, 1, 0.9)), Rect2(0, UI.S(36), d, UI.S(14)), HORIZONTAL_ALIGNMENT_CENTER)
	bar_w = vp.x - UI.S(32)
	var track := UI.panel(Vector2(bar_w, UI.S(14)), Color(1, 1, 1, 0.65), int(UI.S(7)))
	track.position = UI.P(16, 118)
	hud.add_child(track)
	bar_fill = UI.panel(Vector2(UI.S(14), UI.S(14)), UI.BUTTER, int(UI.S(7)))
	bar_fill.position = track.position
	hud.add_child(bar_fill)
	for i in 3:
		var st := Star.new()
		st.radius = UI.S(11)
		st.filled = false
		st.position = track.position + Vector2(bar_w * (0.34 + 0.33 * i) if i < 2 else bar_w - UI.S(8), UI.S(7))
		hud.add_child(st)
		stars_marks.append(st)
	chips = Control.new()
	hud.add_child(chips)


func _progress() -> float:
	var need: Dictionary = cfg.get("collect", {})
	var total := 0.0
	var have := 0.0
	for t in need:
		total += need[t]
		have += mini(board.collected.get(t, 0), need[t])
	var target: int = cfg.get("score", 0)
	if target > 0:
		total += target / 10.0
		have += minf(board.score, target) / 10.0
	return clampf(have / maxf(1.0, total), 0.0, 1.0)


func _refresh() -> void:
	moves_label.text = str(board.moves)
	if not coach.is_empty() and board.moves < cfg["moves"]:
		_end_tutorial()
	var p := _progress()
	create_tween().tween_property(bar_fill, "size:x", maxf(UI.S(14), bar_w * p), 0.25)
	for i in 3:
		stars_marks[i].filled = p >= [0.34, 0.67, 1.0][i]
	for c in chips.get_children():
		c.queue_free()
	var need: Dictionary = cfg.get("collect", {})
	var items: Array = []
	for t in need:
		items.append([t, mini(board.collected.get(t, 0), need[t]), need[t]])
	var target: int = cfg.get("score", 0)
	var x := UI.S(16)
	var y := UI.S(150)
	if target > 0:
		items = [[-1, mini(board.score, target), target]]
	for it in items:
		var w := UI.S(104)
		var chip := Panel.new()
		chip.size = Vector2(w, UI.S(36))
		chip.position = Vector2(x, y)
		chip.add_theme_stylebox_override("panel", UI.soft(Color(1, 1, 1, 0.92), UI.S(18), 4.0))
		chips.add_child(chip)
		var tx := UI.S(12)
		if it[0] >= 0:
			var icon := TextureRect.new()
			icon.texture = Tile.texture_for(it[0])
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.size = Vector2(UI.S(28), UI.S(28))
			icon.position = Vector2(UI.S(6), UI.S(4))
			chip.add_child(icon)
			tx = UI.S(38)
		var done: bool = it[1] >= it[2]
		var main := UI.fl(str(it[1]), UI.S(17), UI.SAGE if done else UI.PLUM)
		var sz := main.get_theme_font("font").get_string_size(str(it[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, int(UI.S(17)))
		UI.place_label(chip, main, Rect2(tx, 0, sz.x + UI.S(2), UI.S(36)))
		UI.place_label(chip, UI.fl("/%d" % it[2], UI.S(13), UI.FAINT), Rect2(tx + sz.x + UI.S(2), UI.S(2), UI.S(50), UI.S(36)))
		x += w + UI.S(10)


func _build_boosters(cy: float) -> void:
	var kinds := [["hammer", UI.CORAL], ["shuffle", UI.TEAL], ["hint", UI.BUTTER]]
	var icons := {"hammer": "hammer", "shuffle": "shuffle", "hint": "bulb"}
	var d := UI.S(58)
	for i in 3:
		var k: String = kinds[i][0]
		var cx := vp.x / 2.0 + (i - 1) * UI.S(102)
		var b := UI.button("", kinds[i][1], Vector2(d, d), UI.S(20))
		b.position = Vector2(cx - d / 2.0, cy - d / 2.0)
		var ic := UI.icon_node(icons[k], Color.WHITE, UI.S(26))
		ic.position = b.size / 2.0 - Vector2(0, UI.S(2))
		b.add_child(ic)
		b.pressed.connect(func(): _booster(k))
		hud.add_child(b)
		var badge := Panel.new()
		badge.size = Vector2(UI.S(22), UI.S(22))
		badge.position = b.position + Vector2(d - UI.S(14), -UI.S(6))
		badge.add_theme_stylebox_override("panel", UI.box(kinds[i][1].darkened(0.1), int(UI.S(11))))
		hud.add_child(badge)
		var bl := UI.fl(str(Game.boosters.get(k, 0)), UI.S(12), Color.WHITE)
		UI.place_label(badge, bl, Rect2(0, 0, UI.S(22), UI.S(22)), HORIZONTAL_ALIGNMENT_CENTER)
		badge_labels[k] = bl


func _booster(kind: String) -> void:
	if ended or paused or board.busy:
		return
	if Game.boosters.get(kind, 0) <= 0:
		return
	match kind:
		"hammer":
			if board.hammer_mode:
				board.hammer_mode = false
				_toast("")
				return
			board.hammer_mode = true
			_toast("Tap a tile to smash it")
			return
		"shuffle":
			Game.use_booster("shuffle")
			board.shuffle_booster()
		"hint":
			Game.use_booster("hint")
			board.show_hint()
	_sync_badges()


func _consume(kind: String) -> void:
	Game.use_booster(kind)
	_toast("")
	_sync_badges()


func _sync_badges() -> void:
	for k in badge_labels:
		badge_labels[k].text = str(Game.boosters.get(k, 0))


var _toast_node: Control


func _toast(text: String) -> void:
	if _toast_node != null:
		_toast_node.queue_free()
		_toast_node = null
	if text == "":
		return
	var l := UI.fl(text, UI.S(15), UI.PLUM)
	var w := UI.S(220)
	var p := Panel.new()
	p.size = Vector2(w, UI.S(34))
	p.position = Vector2((vp.x - w) / 2.0, UI.S(196))
	p.add_theme_stylebox_override("panel", UI.soft(Color.WHITE, UI.S(17), 4.0))
	hud.add_child(p)
	UI.place_label(p, l, Rect2(0, 0, w, UI.S(34)), HORIZONTAL_ALIGNMENT_CENTER)
	_toast_node = p


func _callout(text: String, chain: int) -> void:
	var l := UI.fl(text, UI.S(58), Color("#FFD54A"))
	l.add_theme_color_override("font_outline_color", Color("#E8603E"))
	l.add_theme_constant_override("outline_size", int(UI.S(9)))
	var w := vp.x
	UI.place_label(hud, l, Rect2(0, vp.y * 0.34, w, UI.S(80)), HORIZONTAL_ALIGNMENT_CENTER)
	l.pivot_offset = Vector2(w / 2.0, UI.S(40))
	l.rotation = deg_to_rad(-4)
	var pill := Panel.new()
	pill.size = Vector2(UI.S(130), UI.S(40))
	pill.position = Vector2((vp.x - UI.S(130)) / 2.0, vp.y * 0.34 + UI.S(92))
	pill.add_theme_stylebox_override("panel", UI.soft(UI.TEAL, UI.S(20), 6.0))
	hud.add_child(pill)
	UI.place_label(pill, UI.fl("Chain ×%d" % chain, UI.S(20), Color.WHITE), Rect2(0, 0, UI.S(130), UI.S(40)), HORIZONTAL_ALIGNMENT_CENTER)
	l.scale = Vector2(0.4, 0.4)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(l, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.3).set_delay(0.7)
	tw.tween_property(pill, "modulate:a", 0.0, 0.3).set_delay(0.7)
	tw.chain().tween_callback(func():
		l.queue_free()
		pill.queue_free())


func _tutorial() -> void:
	await get_tree().create_timer(1.3).timeout
	if ended or board.engine == null:
		return
	var mv: Dictionary = board.engine.find_move()
	if mv.is_empty():
		return
	var card := Panel.new()
	card.size = Vector2(vp.x - UI.S(40), UI.S(96))
	card.position = Vector2(UI.S(20), vp.y - UI.S(178))
	card.add_theme_stylebox_override("panel", UI.soft(Color.WHITE, UI.S(24), 8.0))
	UI.place_label(card, UI.fl("Swap to match 3", UI.S(22), UI.CORAL), Rect2(UI.S(18), UI.S(10), card.size.x, UI.S(30)))
	UI.place_label(card, UI.label("Drag a tile next to a matching pair.", UI.S(14), UI.PLUM), Rect2(UI.S(18), UI.S(44), card.size.x, UI.S(40)))
	hud.add_child(card)
	var skip := UI.link("Skip tutorial", Vector2(vp.x, UI.S(34)), UI.S(15))
	skip.position = Vector2(0, vp.y - UI.S(72))
	skip.pressed.connect(_end_tutorial)
	hud.add_child(skip)
	var hand := Node2D.new()
	hand.draw.connect(func():
		hand.draw_circle(Vector2(3, 5), UI.S(17), Color(0, 0, 0, 0.18))
		hand.draw_circle(Vector2.ZERO, UI.S(16), Color.WHITE)
		hand.draw_arc(Vector2.ZERO, UI.S(16), 0, TAU, 32, UI.CORAL, UI.S(3), true))
	hud.add_child(hand)
	coach = [card, skip, hand]
	var a: Vector2 = board.position + board._center(mv["a"].x, mv["a"].y)
	var b: Vector2 = board.position + board._center(mv["b"].x, mv["b"].y)
	hand.position = a
	var tw := create_tween().set_loops()
	tw.tween_property(hand, "position", b, 0.8).from(a).set_trans(Tween.TRANS_SINE)
	tw.tween_interval(0.5)


func _end_tutorial() -> void:
	for n in coach:
		if is_instance_valid(n):
			n.queue_free()
	coach = []
	Game.finish_tutorial()


func _shake() -> void:
	if Game.reduce_motion:
		return
	var tw := create_tween()
	for i in 4:
		tw.tween_property(hud, "position", Vector2(randf_range(-9, 9), randf_range(-9, 9)), 0.04)
	tw.tween_property(hud, "position", Vector2.ZERO, 0.05)


func _pause() -> void:
	if ended or paused or board.busy:
		return
	paused = true
	var layer := Node2D.new()
	add_child(layer)
	var dim := ColorRect.new()
	dim.color = Color(0.29, 0.23, 0.31, 0.35)
	dim.size = vp
	layer.add_child(dim)
	var w := UI.S(300)
	var c := UI.card(Vector2(w, UI.S(326)), 30)
	c.position = Vector2((vp.x - w) / 2.0, UI.S(230))
	layer.add_child(c)
	UI.place_label(c, UI.fl("Paused", UI.S(28)), Rect2(0, UI.S(26), w, UI.S(40)), HORIZONTAL_ALIGNMENT_CENTER)
	var opts := [["sound", "sfx"], ["music", "music"]]
	for i in 2:
		var key: String = opts[i][1]
		var b := Button.new()
		b.size = Vector2(UI.S(50), UI.S(50))
		b.position = Vector2(w / 2.0 + (i - 1) * UI.S(62) + UI.S(6), UI.S(80))
		b.focus_mode = Control.FOCUS_NONE
		var paint := func():
			var on: bool = Game.get(key)
			for st in ["normal", "hover", "pressed", "focus"]:
				b.add_theme_stylebox_override(st, UI.box(Color("#F1E4CF") if on else Color("#E8E1D6"), int(UI.S(25))))
		paint.call()
		var ic := UI.icon_node(opts[i][0], UI.TEAL, UI.S(22))
		ic.position = b.size / 2.0
		b.add_child(ic)
		b.pressed.connect(func():
			Game.set_flag(key, not Game.get(key))
			paint.call()
			ic.color = UI.TEAL if Game.get(key) else UI.FAINT
			ic.queue_redraw())
		c.add_child(b)
	var resume := UI.button("Resume", UI.CORAL, Vector2(w - UI.S(40), UI.S(58)), UI.S(22))
	resume.position = Vector2(UI.S(20), UI.S(148))
	resume.pressed.connect(func():
		paused = false
		layer.queue_free())
	c.add_child(resume)
	var restart := UI.button("Restart", UI.SAGE, Vector2(w - UI.S(40), UI.S(46)), UI.S(18))
	restart.position = Vector2(UI.S(20), UI.S(222))
	restart.pressed.connect(func():
		Game.current = level_no
		Game.go("level"))
	c.add_child(restart)
	var quit := UI.link("Quit to levels", Vector2(w, UI.S(36)), UI.S(14))
	quit.position = Vector2(0, UI.S(280))
	quit.pressed.connect(func():
		Game.go("map"))
	c.add_child(quit)


func _on_won() -> void:
	if ended:
		return
	ended = true
	var ratio := float(board.moves) / float(cfg["moves"])
	var earned := 3 if ratio >= 0.4 else (2 if ratio >= 0.2 else 1)
	if level_no == 1:
		earned = 3
	var before: int = Game.stars_for(level_no)
	Game.complete(level_no, earned)
	if not Game.tutorial_done:
		_end_tutorial()
	Game.buzz(120)
	Game.play("win")
	_win_sheet(earned, maxi(0, earned - before), before == 0 and level_no == 1)


func _on_failed() -> void:
	if ended:
		return
	ended = true
	Game.play("fail")
	_fail_card()


func _chip(parent: Control, rect: Rect2, left: String, right: String, right_color: Color = UI.PLUM) -> void:
	var p := Panel.new()
	p.size = rect.size
	p.position = rect.position
	p.add_theme_stylebox_override("panel", UI.soft(Color.WHITE, UI.S(18), 5.0))
	parent.add_child(p)
	UI.place_label(p, UI.fl(left, UI.S(13), UI.MUTED), Rect2(UI.S(14), 0, rect.size.x, rect.size.y))
	UI.place_label(p, UI.fl(right, UI.S(20), right_color), Rect2(0, 0, rect.size.x - UI.S(14), rect.size.y), HORIZONTAL_ALIGNMENT_RIGHT)


func _win_sheet(earned: int, gained: int, first: bool = false) -> void:
	for n in bg_nodes:
		if is_instance_valid(n):
			n.queue_free()
	hud.visible = false
	var layer := Node2D.new()
	add_child(layer)
	var room := UI.room(layer, vp, Game.room_id)
	var nxt0: String = Game.next_item(Game.room_id)
	var can0: bool = nxt0 != "" and Game.balance() >= Rooms.item(Game.room_id, nxt0)["cost"]
	var top := minf(UI.S(330) if can0 else UI.S(380), vp.y - UI.S(520))
	UI.sheet(layer, vp, top)
	for s in 3:
		var st := Star.new()
		st.radius = UI.S(46) if s == 1 else UI.S(33)
		st.filled = s < earned
		st.position = Vector2(vp.x / 2.0 + (s - 1) * UI.S(100), top - UI.S(8) + (0.0 if s == 1 else UI.S(14)))
		st.scale = Vector2.ZERO
		layer.add_child(st)
		create_tween().tween_property(st, "scale", Vector2.ONE, 0.45).set_delay(0.3 + s * 0.25) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	UI.place_label(layer, UI.fl("Great start!" if first else "Level complete!", UI.S(32), UI.CORAL), Rect2(0, top + UI.S(52), vp.x, UI.S(44)), HORIZONTAL_ALIGNMENT_CENTER)
	var mx := UI.S(20)
	var cw := (vp.x - mx * 2.0 - UI.S(10)) / 2.0
	var group := Control.new()
	layer.add_child(group)
	var score := str(board.score)
	if score.length() > 3:
		score = score.substr(0, score.length() - 3) + "," + score.substr(score.length() - 3)
	_chip(group, Rect2(mx, top + UI.S(112), cw, UI.S(46)), "Score", score)
	_chip(group, Rect2(mx + cw + UI.S(10), top + UI.S(112), cw, UI.S(46)), "Stars", "+%d ★" % gained if gained > 0 else "+0 ★", UI.PLUM)
	var ban := Panel.new()
	ban.size = Vector2(vp.x - mx * 2.0, UI.S(76))
	ban.position = Vector2(mx, top + UI.S(172))
	ban.add_theme_stylebox_override("panel", UI.box(Color("#FCE8C8"), int(UI.S(20))))
	layer.add_child(ban)
	var nxt: String = Game.next_item(Game.room_id)
	var can := false
	var title := "Room complete"
	var sub := "All items placed"
	if nxt != "":
		var it := Rooms.item(Game.room_id, nxt)
		can = Game.balance() >= it["cost"]
		title = "You have %d stars" % Game.balance()
		sub = "%s costs %d. %s" % [it["name"], it["cost"], "Ready to place it!" if can else "Keep playing."]
		if first:
			title = "You earned 3 stars"
			sub = "Use them to place your first piece of furniture. First item costs %d." % it["cost"]
	UI.place_label(ban, UI.fl(title, UI.S(17)), Rect2(UI.S(16), UI.S(12), ban.size.x, UI.S(26)))
	var sl := UI.label(sub, UI.S(12), UI.MUTED)
	sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UI.place_label(ban, sl, Rect2(UI.S(16), UI.S(40), ban.size.x - UI.S(32), UI.S(32)), HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
	var y := top + UI.S(268)
	if can:
		var deco := UI.button("Decorate", UI.SAGE, Vector2(vp.x - mx * 2.0, UI.S(56)), UI.S(24))
		deco.position = Vector2(mx, y)
		deco.pressed.connect(func():
			Game.place_item = nxt
			Game.go("place"))
		layer.add_child(deco)
		y += UI.S(70)
	var last := level_no >= Game.LEVEL_COUNT
	var next := UI.button("Levels" if last else "Next level", UI.CORAL, Vector2(vp.x - mx * 2.0, UI.S(70)), UI.S(30))
	next.position = Vector2(mx, y)
	next.pressed.connect(func():
		if last:
			Game.go("map")
		else:
			Game.intro_from = "map"
			Game.go("level_intro"))
	layer.add_child(next)
	var rp := UI.link("Replay", Vector2(vp.x / 2.0, UI.S(44)), UI.S(16))
	rp.position = Vector2(0, y + UI.S(78))
	rp.pressed.connect(func():
		Game.current = level_no
		Game.go("level"))
	layer.add_child(rp)
	var lv := UI.link("Levels", Vector2(vp.x / 2.0, UI.S(44)), UI.S(16))
	lv.position = Vector2(vp.x / 2.0, y + UI.S(78))
	lv.pressed.connect(func():
		Game.go("map"))
	layer.add_child(lv)
	if not Game.reduce_motion:
		_confetti(layer)


func _confetti(layer: Node) -> void:
	var p := CPUParticles2D.new()
	p.position = Vector2(vp.x / 2.0, -20)
	p.amount = 50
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
	layer.add_child(p)
	p.emitting = true


func _fail_card() -> void:
	var layer := Node2D.new()
	add_child(layer)
	var dim := ColorRect.new()
	dim.color = Color(0.29, 0.23, 0.31, 0.35)
	dim.size = vp
	layer.add_child(dim)
	var w := vp.x - UI.S(64)
	var c := UI.card(Vector2(w, UI.S(384)), 30)
	c.position = Vector2(UI.S(32), UI.S(230))
	layer.add_child(c)
	var close := UI.close_button(Vector2(w - UI.S(48), UI.S(12)))
	close.pressed.connect(func():
		Game.go("map"))
	c.add_child(close)
	UI.place_label(c, UI.fl("Out of moves", UI.S(30)), Rect2(0, UI.S(24), w, UI.S(42)), HORIZONTAL_ALIGNMENT_CENTER)
	UI.place_label(c, UI.label("So close! Just a few more to go.", UI.S(13), UI.MUTED), Rect2(0, UI.S(72), w, UI.S(20)), HORIZONTAL_ALIGNMENT_CENTER)
	var need: Dictionary = cfg.get("collect", {})
	var items: Array = []
	for t in need:
		items.append([t, mini(board.collected.get(t, 0), need[t]), need[t]])
	if items.is_empty():
		items.append([-1, mini(board.score, cfg.get("score", 1)), cfg.get("score", 1)])
	var cw := UI.S(110)
	var x0 := (w - (cw * items.size() + UI.S(10) * (items.size() - 1))) / 2.0
	for i in items.size():
		var it: Array = items[i]
		var chip := Panel.new()
		chip.size = Vector2(cw, UI.S(46))
		chip.position = Vector2(x0 + i * (cw + UI.S(10)), UI.S(104))
		chip.add_theme_stylebox_override("panel", UI.soft(Color.WHITE, UI.S(18), 5.0))
		c.add_child(chip)
		var tx := UI.S(14)
		if it[0] >= 0:
			var icon := TextureRect.new()
			icon.texture = Tile.texture_for(it[0])
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.size = Vector2(UI.S(34), UI.S(34))
			icon.position = Vector2(UI.S(6), UI.S(6))
			chip.add_child(icon)
			tx = UI.S(44)
		var done: bool = it[1] >= it[2]
		UI.place_label(chip, UI.fl("%d/%d" % [it[1], it[2]], UI.S(16), UI.SAGE if done else UI.CORAL), Rect2(tx, 0, cw, UI.S(46)))
	var can: bool = Game.balance() >= EXTRA_COST
	var extra := UI.button("+%d moves" % EXTRA_MOVES, UI.SAGE, Vector2(w - UI.S(40), UI.S(56)), UI.S(22))
	extra.position = Vector2(UI.S(20), UI.S(170))
	extra.disabled = not can
	extra.text = ""
	var el := UI.fl("+%d moves" % EXTRA_MOVES, UI.S(22), Color.WHITE)
	UI.place_label(extra, el, Rect2(0, 0, extra.size.x - UI.S(60), UI.S(50)), HORIZONTAL_ALIGNMENT_CENTER)
	var cost := Panel.new()
	cost.size = Vector2(UI.S(58), UI.S(26))
	cost.position = Vector2(extra.size.x / 2.0 + UI.S(38), UI.S(11))
	cost.add_theme_stylebox_override("panel", UI.box(Color(0, 0, 0, 0.22), int(UI.S(13))))
	cost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	extra.add_child(cost)
	UI.place_label(cost, UI.fl("%d ★" % EXTRA_COST, UI.S(14), Color.WHITE), Rect2(0, 0, UI.S(58), UI.S(26)), HORIZONTAL_ALIGNMENT_CENTER)
	extra.pressed.connect(func():
		if Game.spend(EXTRA_COST):
			board.moves += EXTRA_MOVES
			ended = false
			board.busy = false
			board.changed.emit()
			layer.queue_free())
	c.add_child(extra)
	var retry := UI.button("Try again", UI.CORAL, Vector2(w - UI.S(40), UI.S(62)), UI.S(26))
	retry.position = Vector2(UI.S(20), UI.S(244))
	retry.pressed.connect(func():
		Game.current = level_no
		Game.go("level"))
	c.add_child(retry)
	var back := UI.link("Back to levels", Vector2(w, UI.S(40)), UI.S(14))
	back.position = Vector2(0, UI.S(326))
	back.pressed.connect(func():
		Game.go("map"))
	c.add_child(back)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if not paused:
			_pause()

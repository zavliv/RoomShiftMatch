extends Control

signal changed
signal won
signal failed
signal big_event
signal hammer_used
signal chain_called(name: String, chain: int)

const E := preload("res://scripts/match_engine.gd")
const Tile := preload("res://scripts/tile.gd")
const UI := preload("res://scripts/ui.gd")

const COLS := 7
const ROWS := 8
const CELL := 88.0

var engine
var tiles: Array = []
var busy := true
var score := 0
var moves := 0
var collected := {}
var level := {}
var selected := Vector2i(-1, -1)
var dragging := false
var hammer_mode := false
var hint_cells: Array = []
var press_cell := Vector2i.ZERO
var press_pos := Vector2.ZERO


func _ready() -> void:
	size = Vector2(COLS * CELL, ROWS * CELL)
	custom_minimum_size = size
	clip_contents = true


func setup(cfg: Dictionary) -> void:
	level = cfg
	moves = cfg["moves"]
	score = 0
	collected = {}
	engine = E.new(COLS, ROWS, cfg["types"], cfg["seed"])
	busy = true
	_build_tiles(true)
	changed.emit()
	await get_tree().create_timer(0.9).timeout
	busy = false


func _sfx(name: String) -> void:
	var g := get_node_or_null("/root/Game")
	if g:
		g.play(name)


func _buzz(ms: int) -> void:
	var g := get_node_or_null("/root/Game")
	if g:
		g.buzz(ms)


func goal_met() -> bool:
	var need: Dictionary = level.get("collect", {})
	for t in need:
		if collected.get(t, 0) < need[t]:
			return false
	return score >= level.get("score", 0)


func _draw() -> void:
	draw_style_box(UI.box(UI.CREAM, 30), Rect2(Vector2.ZERO, size))
	for r in ROWS:
		for c in COLS:
			if (r + c) % 2 == 0:
				draw_rect(Rect2(c * CELL, r * CELL, CELL, CELL), Color(0.95, 0.89, 0.78, 0.55))


func _center(c: int, r: int) -> Vector2:
	return Vector2((c + 0.5) * CELL, (r + 0.5) * CELL)


func _make_tile(type: int, k: int = 0) -> Node2D:
	var t := Tile.new()
	t.type = type
	t.kind = k
	t.tile_size = CELL - 8.0
	add_child(t)
	return t


func _build_tiles(animate: bool) -> void:
	for child in get_children():
		child.queue_free()
	tiles = []
	for r in ROWS:
		var row: Array = []
		for c in COLS:
			var t := _make_tile(engine.grid[r][c], engine.kind[r][c])
			var home := _center(c, r)
			if animate:
				t.position = home + Vector2(0, -(ROWS + 1) * CELL)
				var tw := create_tween()
				tw.tween_property(t, "position", home, 0.45).set_delay(c * 0.04 + (ROWS - r) * 0.025) \
					.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			else:
				t.position = home
			row.append(t)
		tiles.append(row)


func _cell_at(p: Vector2) -> Vector2i:
	if not Rect2(Vector2.ZERO, size).has_point(p):
		return Vector2i(-1, -1)
	return Vector2i(int(p.x / CELL), int(p.y / CELL))


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_press()
		else:
			_release()
	elif event is InputEventMouseMotion and dragging:
		_motion()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		dragging = false


func _press() -> void:
	if busy or moves <= 0:
		return
	var cell := _cell_at(get_local_mouse_position())
	if cell.x < 0:
		return
	if hammer_mode:
		hammer_mode = false
		_use_hammer(cell)
		return
	if selected.x >= 0 and engine.is_adjacent(selected, cell):
		var from := selected
		_set_selected(Vector2i(-1, -1))
		_request_swap(from, cell)
		return
	press_cell = cell
	press_pos = get_local_mouse_position()
	dragging = true


func _motion() -> void:
	var d := get_local_mouse_position() - press_pos
	if d.length() < CELL * 0.4:
		return
	dragging = false
	var dir := Vector2i(signi(int(d.x)), 0) if absf(d.x) > absf(d.y) else Vector2i(0, signi(int(d.y)))
	_set_selected(Vector2i(-1, -1))
	_request_swap(press_cell, press_cell + dir)


func _release() -> void:
	if not dragging:
		return
	dragging = false
	if selected == press_cell:
		_set_selected(Vector2i(-1, -1))
	else:
		_set_selected(press_cell)


func _set_selected(cell: Vector2i) -> void:
	if selected.x >= 0 and tiles[selected.y][selected.x] != null:
		tiles[selected.y][selected.x].selected = false
	selected = cell
	if cell.x >= 0 and tiles[cell.y][cell.x] != null:
		tiles[cell.y][cell.x].selected = true


func _move_pair(ta: Node2D, tb: Node2D, pa: Vector2, pb: Vector2, duration: float) -> void:
	var tw := create_tween().set_parallel(true)
	tw.tween_property(ta, "position", pa, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(tb, "position", pb, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tw.finished


func _request_swap(a: Vector2i, b: Vector2i) -> void:
	if busy or moves <= 0 or not engine.in_bounds(a) or not engine.in_bounds(b):
		return
	busy = true
	var ta: Node2D = tiles[a.y][a.x]
	var tb: Node2D = tiles[b.y][b.x]
	var res: Dictionary = engine.try_swap(a, b)
	if not res["valid"]:
		await _move_pair(ta, tb, _center(b.x, b.y), _center(a.x, a.y), 0.1)
		await _move_pair(ta, tb, _center(a.x, a.y), _center(b.x, b.y), 0.1)
		busy = false
		return
	await _move_pair(ta, tb, _center(b.x, b.y), _center(a.x, a.y), 0.12)
	tiles[a.y][a.x] = tb
	tiles[b.y][b.x] = ta
	moves -= 1
	changed.emit()
	_buzz(18)
	_sfx("swap")
	await _resolve(res["swap"], res["forced"])
	if goal_met():
		won.emit()
		return
	if moves <= 0:
		failed.emit()
		return
	if engine.find_move().is_empty():
		await _shuffle()
	busy = false


func _use_hammer(cell: Vector2i) -> void:
	busy = true
	hammer_used.emit()
	_clear_hint()
	_set_selected(Vector2i(-1, -1))
	_buzz(30)
	await _resolve([], {cell: -1})
	if goal_met():
		won.emit()
		return
	if engine.find_move().is_empty():
		await _shuffle()
	busy = false


func show_hint() -> void:
	if busy:
		return
	var mv: Dictionary = engine.find_move()
	if mv.is_empty():
		return
	_clear_hint()
	for c in [mv["a"], mv["b"]]:
		var t: Node2D = tiles[c.y][c.x]
		if t != null:
			hint_cells.append(t)
			var tw := create_tween().set_loops(4)
			tw.tween_property(t, "scale", Vector2(1.18, 1.18), 0.28).set_trans(Tween.TRANS_SINE)
			tw.tween_property(t, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_SINE)
	get_tree().create_timer(2.4).timeout.connect(_clear_hint)


func _clear_hint() -> void:
	for t in hint_cells:
		if is_instance_valid(t):
			t.scale = Vector2.ONE
	hint_cells = []


func shuffle_booster() -> void:
	if busy:
		return
	busy = true
	await _shuffle()
	busy = false


func _resolve(swap_cells: Array, forced: Dictionary) -> void:
	var chain := 0
	var first_swap := swap_cells
	var first_forced := forced
	while true:
		var s: Dictionary = engine.step(first_swap, first_forced)
		first_swap = []
		first_forced = {}
		if s.is_empty() or (s["cleared"].is_empty() and s["created"].is_empty()):
			break
		chain += 1
		_sfx("pop")
		var n: int = s["cleared"].size()
		score += n * 10 * chain
		for t in s["cleared_types"]:
			collected[t] = collected.get(t, 0) + s["cleared_types"][t]
		changed.emit()
		var popped: Array = []
		var pop := create_tween().set_parallel(true)
		for cell in s["cleared"]:
			var t: Node2D = tiles[cell.y][cell.x]
			tiles[cell.y][cell.x] = null
			popped.append(t)
			_burst(t.position, Tile.MAIN[t.type])
			pop.tween_property(t, "scale", Vector2(0.1, 0.1), 0.2).set_ease(Tween.EASE_IN)
			pop.tween_property(t, "modulate:a", 0.0, 0.2)
		for made in s["created"]:
			var t: Node2D = tiles[made["cell"].y][made["cell"].x]
			t.set_kind(made["kind"])
			var grow := create_tween()
			grow.tween_property(t, "scale", Vector2.ONE, 0.3).from(Vector2(1.5, 1.5)) \
				.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if chain >= 2:
			chain_called.emit(["", "", "Nice!", "Great!", "Sweet!", "Amazing!"][mini(chain, 5)], chain)
		if n >= 7 or s["forced"] or not s["created"].is_empty():
			big_event.emit()
			_buzz(40)
		if popped.is_empty():
			await get_tree().create_timer(0.1).timeout
		else:
			await pop.finished
		for t in popped:
			t.queue_free()
		var drop := create_tween().set_parallel(true)
		for m in engine.apply_gravity():
			var t: Node2D = tiles[m["from"].y][m["from"].x]
			tiles[m["from"].y][m["from"].x] = null
			tiles[m["to"].y][m["to"].x] = t
			drop.tween_property(t, "position", _center(m["to"].x, m["to"].y), 0.26) \
				.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var filled: Array = engine.refill()
		var per_col := {}
		for cell in filled:
			per_col[cell.x] = per_col.get(cell.x, 0) + 1
		for cell in filled:
			var t := _make_tile(engine.grid[cell.y][cell.x])
			t.position = Vector2((cell.x + 0.5) * CELL, (cell.y - per_col[cell.x] + 0.5) * CELL)
			tiles[cell.y][cell.x] = t
			drop.tween_property(t, "position", _center(cell.x, cell.y), 0.32) \
				.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await drop.finished


func _burst(pos: Vector2, color: Color) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.one_shot = true
	p.amount = 9
	p.lifetime = 0.55
	p.explosiveness = 1.0
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.initial_velocity_min = 140.0
	p.initial_velocity_max = 300.0
	p.gravity = Vector2(0, 700)
	p.scale_amount_min = 5.0
	p.scale_amount_max = 11.0
	p.color = color
	add_child(p)
	p.emitting = true
	get_tree().create_timer(1.0).timeout.connect(p.queue_free)


func _float_text(text: String) -> void:
	var l := UI.label(text, 76, Color("#E8603E"))
	l.size = Vector2(size.x, 100)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(0, size.y * 0.4)
	l.pivot_offset = Vector2(size.x / 2.0, 50)
	add_child(l)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(l, "position:y", size.y * 0.25, 0.8)
	tw.tween_property(l, "scale", Vector2(1.15, 1.15), 0.25).from(Vector2(0.4, 0.4)).set_trans(Tween.TRANS_BACK)
	tw.tween_property(l, "modulate:a", 0.0, 0.35).set_delay(0.5)
	tw.finished.connect(l.queue_free)


func _shuffle() -> void:
	_float_text("Shuffle")
	await get_tree().create_timer(0.5).timeout
	engine.reshuffle()
	_build_tiles(true)
	await get_tree().create_timer(0.9).timeout

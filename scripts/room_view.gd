extends Node2D

signal slot_pressed(item_id: String)

const Rooms := preload("res://scripts/rooms.gd")
const UI := preload("res://scripts/ui.gd")
const Star := preload("res://scripts/star.gd")

const ORDER := ["curtains", "frames", "shelf", "rug", "sofa", "table", "lamp", "plant"]
const DESIGN := Vector2(390, 540)

var room_id := "living"
var unit := 1.0
var show_slots := false
var empty := false
var show_all := false
var preview_item := ""
var preview_style := 0
var holders := {}
var _bubbles: Array = []
var _time := 0.0


func _game() -> Node:
	return Engine.get_main_loop().root.get_node("Game")


func setup(rid: String, px_per_unit: float) -> void:
	room_id = rid
	unit = px_per_unit
	refresh()


func room_size() -> Vector2:
	return DESIGN * unit


func _tex(item_id: String, style: int) -> Texture2D:
	return load(Rooms.art_path(room_id, item_id, style))


func _sprite(item_id: String, style: int) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.texture = _tex(item_id, style)
	sp.centered = false
	sp.scale = Vector2.ONE * (unit / 2.0)
	return sp


func refresh() -> void:
	for c in get_children():
		c.queue_free()
	holders = {}
	_bubbles = []
	add_child(_sprite("shell", 0))
	if not empty:
		var done: Dictionary = _game().placed_in(room_id)
		for id in ORDER:
			var style := -1
			if id == preview_item:
				style = preview_style
			elif done.has(id):
				style = done[id]
			elif show_all:
				style = 0
			if style < 0:
				continue
			var it := Rooms.item(room_id, id)
			var holder := Node2D.new()
			holder.position = it["pos"] * unit
			var sp := _sprite(id, style)
			sp.position = -holder.position
			holder.add_child(sp)
			add_child(holder)
			holders[id] = holder
	if show_slots and not empty:
		_add_slots()


func _add_slots() -> void:
	var done: Dictionary = _game().placed_in(room_id)
	for it in Rooms.room(room_id)["items"]:
		if done.has(it["id"]):
			continue
		var can: bool = _game().balance() >= it["cost"]
		var d := 84.0
		var b := UI.button(str(it["cost"]), UI.CORAL if can else Color("#B9AEA0"), Vector2(d, d), 30)
		var circle := int(d / 2.0)
		var fill := Color.WHITE if can else Color(1, 1, 1, 0.8)
		var edge := UI.CORAL if can else Color("#B9AEA0")
		for key in ["normal", "hover", "pressed", "focus", "disabled"]:
			var sb := UI.box(fill, circle, edge, 6)
			sb.set_border_width_all(5)
			sb.border_color = edge
			sb.content_margin_top = 34
			b.add_theme_stylebox_override(key, sb)
		for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
			b.add_theme_color_override(key, UI.PLUM)
		b.position = it.get("slot", it["pos"]) * unit - Vector2(d, d) / 2.0
		b.pivot_offset = Vector2(d, d) / 2.0
		var star := Star.new()
		star.radius = 15.0
		star.position = Vector2(d / 2.0, 28)
		star.filled = can
		b.add_child(star)
		var id: String = it["id"]
		b.pressed.connect(func(): slot_pressed.emit(id))
		add_child(b)
		_bubbles.append({"node": b, "can": can, "phase": randf() * 3.0})


func _process(delta: float) -> void:
	_time += delta
	for e in _bubbles:
		var b: Control = e["node"]
		if e["can"]:
			var k := 1.0 + 0.07 * sin(_time * 3.4 + e["phase"])
			b.scale = Vector2(k, k)


func pop(item_id: String) -> void:
	var h: Node2D = holders.get(item_id)
	if h == null:
		return
	h.scale = Vector2(0.5, 0.5)
	h.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(h, "modulate:a", 1.0, 0.15)
	tw.tween_property(h, "scale", Vector2(1.08, 1.08), 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_property(h, "scale", Vector2.ONE, 0.18)
	var ring := Node2D.new()
	ring.position = h.position
	var r := 70.0 * unit / 1.8
	ring.draw.connect(func(): ring.draw_arc(Vector2.ZERO, r, 0, TAU, 48, Color(1, 1, 1, 0.9), 6.0, true))
	add_child(ring)
	ring.scale = Vector2(0.4, 0.4)
	var rt := create_tween().set_parallel(true)
	rt.tween_property(ring, "scale", Vector2(2.2, 2.2), 0.6).set_ease(Tween.EASE_OUT)
	rt.tween_property(ring, "modulate:a", 0.0, 0.6)
	rt.finished.connect(ring.queue_free)
	var p := CPUParticles2D.new()
	p.position = h.position
	p.one_shot = true
	p.amount = 18
	p.lifetime = 0.9
	p.explosiveness = 1.0
	p.spread = 180.0
	p.direction = Vector2(0, -1)
	p.initial_velocity_min = 150.0
	p.initial_velocity_max = 380.0
	p.gravity = Vector2(0, 360)
	p.scale_amount_min = 6.0
	p.scale_amount_max = 14.0
	p.color = Color("#FFE17D")
	add_child(p)
	p.emitting = true
	get_tree().create_timer(1.3).timeout.connect(p.queue_free)

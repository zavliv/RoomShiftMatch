extends Node2D

const UI := preload("res://scripts/ui.gd")
const Rooms := preload("res://scripts/rooms.gd")
const RoomView := preload("res://scripts/room_view.gd")

var vp: Vector2
var after_clip: Control
var after_room: Node2D
var handle: Panel
var knob: Control
var hx := 0.0
var dragging := false
var top_y := 0.0


func _ready() -> void:
	vp = get_viewport_rect().size
	UI.setup(vp)
	var rid: String = Game.room_id
	var unit := vp.x / 390.0
	var top := UI.S(500)
	top_y = top
	var room_y := 0.0
	var bg := UI.backdrop(self, vp)
	bg.color = UI.WALL
	var before := _layer(rid, unit, room_y, true)
	add_child(before)
	after_clip = Control.new()
	after_clip.clip_contents = true
	add_child(after_clip)
	after_room = _inner(rid, unit, room_y, false)
	after_clip.add_child(after_room)
	handle = UI.panel(Vector2(UI.S(3), top + UI.S(30)), Color.WHITE, 2)
	add_child(handle)
	knob = UI.ic_button(44)
	UI.place_label(knob, UI.fl("<>", UI.S(18), UI.CORAL), Rect2(0, 0, UI.S(44), UI.S(44)), HORIZONTAL_ALIGNMENT_CENTER)
	knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(knob)
	_tag("Before", Vector2(UI.S(16), UI.S(80)), Color("#7A6C80"))
	_tag("After", Vector2(vp.x - UI.S(90), UI.S(80)), UI.CORAL)
	UI.sheet(self, vp, top)
	var t := UI.fl("From empty to cozy", UI.S(30), UI.CORAL)
	t.size = Vector2(vp.x, UI.S(44))
	t.position = Vector2(0, top + UI.S(30))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(t)
	var n: int = Rooms.room(rid)["items"].size()
	var s := UI.label("%d items placed. Drag to compare." % n, UI.S(14), UI.MUTED)
	s.size = Vector2(vp.x, UI.S(24))
	s.position = Vector2(0, top + UI.S(80))
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(s)
	var done := UI.button("Done", UI.SAGE, Vector2(vp.x - UI.S(40), UI.S(66)), UI.S(26))
	done.position = Vector2(UI.S(20), top + UI.S(130))
	done.pressed.connect(func():
		Game.go("home"))
	add_child(done)
	var back := UI.link("Back", Vector2(vp.x, UI.S(44)), UI.S(16))
	back.position = Vector2(0, top + UI.S(210))
	back.pressed.connect(func():
		Game.go("room_done"))
	add_child(back)
	_set_x(vp.x * 0.5)


func _layer(rid: String, unit: float, room_y: float, empty: bool) -> Node2D:
	var n := Node2D.new()
	var floor_fill := ColorRect.new()
	floor_fill.color = Color("#D49C68")
	floor_fill.position = Vector2(0, room_y + 400.0 * unit)
	floor_fill.size = Vector2(vp.x, vp.y)
	n.add_child(floor_fill)
	n.add_child(_inner(rid, unit, room_y, empty))
	return n


func _inner(rid: String, unit: float, room_y: float, empty: bool) -> Node2D:
	var holder := Node2D.new()
	var floor_fill := ColorRect.new()
	floor_fill.color = Color("#D49C68")
	floor_fill.position = Vector2(0, room_y + 400.0 * unit)
	floor_fill.size = Vector2(vp.x, vp.y)
	holder.add_child(floor_fill)
	var rv := RoomView.new()
	rv.position = Vector2(0, room_y)
	rv.empty = empty
	holder.add_child(rv)
	rv.setup(rid, unit)
	return holder


func _tag(text: String, pos: Vector2, color: Color) -> void:
	var p := UI.panel(Vector2(UI.S(74), UI.S(30)), color, int(UI.S(15)))
	p.position = pos
	var l := UI.fl(text, UI.S(14), Color.WHITE)
	l.size = p.size
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(l)
	add_child(p)


func _set_x(x: float) -> void:
	hx = clampf(x, 60.0, vp.x - 60.0)
	after_clip.position = Vector2(hx, 0)
	after_clip.size = Vector2(vp.x - hx, vp.y)
	after_room.position = Vector2(-hx, 0)
	handle.position = Vector2(hx - 3.0, 0)
	knob.position = Vector2(hx - UI.S(22), top_y * 0.5 - UI.S(22))


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var y: float = event.position.y
		dragging = event.pressed and y < top_y
		if dragging:
			_set_x(event.position.x)
	elif event is InputEventMouseMotion and dragging:
		_set_x(event.position.x)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Game.go("room_done")

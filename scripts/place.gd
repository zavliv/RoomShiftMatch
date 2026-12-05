extends Node2D

const UI := preload("res://scripts/ui.gd")
const Rooms := preload("res://scripts/rooms.gd")
const Star := preload("res://scripts/star.gd")

var vp: Vector2
var room: Node2D
var rid := "living"
var item_id := ""
var style := 0
var ui: Node2D
var cards: Array = []
var top := 0.0


func _ready() -> void:
	vp = get_viewport_rect().size
	UI.setup(vp)
	rid = Game.room_id
	item_id = Game.place_item
	if item_id == "" or Game.is_placed(rid, item_id):
		item_id = Game.next_item(rid)
	if item_id == "":
		Game.go("home")
		return
	room = UI.room(self, vp, rid)
	room.preview_item = item_id
	room.preview_style = 0
	room.refresh()
	var back := UI.back_button(vp, UI.P(16, 54))
	back.pressed.connect(func():
		Game.go("home"))
	add_child(back)
	UI.star_chip(self, Vector2(vp.x - UI.S(16 + 96), UI.S(54)), Game.balance())
	ui = Node2D.new()
	add_child(ui)
	top = UI.S(470)
	_choose_state()


func _clear() -> void:
	for c in ui.get_children():
		c.queue_free()
	cards = []


func _choose_state() -> void:
	_clear()
	var it := Rooms.item(rid, item_id)
	UI.sheet(ui, vp, top)
	var mx := UI.S(20)
	var total: int = Rooms.room(rid)["items"].size()
	UI.place_label(ui, UI.fl("Choose your %s" % String(it["name"]).to_lower(), UI.S(24)), Rect2(mx, top + UI.S(20), vp.x, UI.S(34)))
	UI.place_label(ui, UI.label("Item %d of %d" % [Game.placed_count(rid) + 1, total], UI.S(13), UI.MUTED), Rect2(0, top + UI.S(26), vp.x - mx, UI.S(24)), HORIZONTAL_ALIGNMENT_RIGHT)
	var n: int = it["styles"].size()
	var gap := UI.S(12)
	var cw := (vp.x - mx * 2.0 - gap * (n - 1)) / float(n)
	var cy := top + UI.S(72)
	var ch := UI.S(112)
	for i in n:
		var card := Panel.new()
		card.size = Vector2(cw, ch)
		card.position = Vector2(mx + i * (cw + gap), cy)
		ui.add_child(card)
		var tex := AtlasTexture.new()
		tex.atlas = load(Rooms.art_path(rid, item_id, i))
		var cr: Rect2 = it["crop"]
		tex.region = Rect2(cr.position * 2.0, cr.size * 2.0)
		var tr := TextureRect.new()
		tr.texture = tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.size = Vector2(cw - UI.S(16), ch - UI.S(42))
		tr.position = Vector2(UI.S(8), UI.S(10))
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(tr)
		UI.place_label(card, UI.fl(String(it["styles"][i]), UI.S(14), UI.MUTED), Rect2(UI.S(10), ch - UI.S(32), cw - UI.S(60), UI.S(26)))
		var st := Star.new()
		st.radius = UI.S(8)
		st.position = Vector2(cw - UI.S(16), ch - UI.S(19))
		card.add_child(st)
		UI.place_label(card, UI.fl(str(it["cost"]), UI.S(15)), Rect2(cw - UI.S(48), ch - UI.S(32), UI.S(20), UI.S(26)), HORIZONTAL_ALIGNMENT_RIGHT)
		var idx := i
		var hit := Button.new()
		hit.flat = true
		hit.size = card.size
		hit.focus_mode = Control.FOCUS_NONE
		hit.pressed.connect(func(): _select(idx))
		card.add_child(hit)
		cards.append(card)
	_select(style)
	var can: bool = Game.balance() >= it["cost"]
	var place := UI.button("", UI.CORAL, Vector2(vp.x - mx * 2.0, UI.S(70)), UI.S(30))
	place.position = Vector2(mx, cy + ch + UI.S(22))
	place.disabled = not can
	var txt := "Place it" if can else "Need %d more stars" % (it["cost"] - Game.balance())
	var pl := UI.fl(txt, UI.S(30), Color.WHITE)
	if can:
		UI.place_label(place, pl, Rect2(0, 0, place.size.x - UI.S(70), UI.S(64)), HORIZONTAL_ALIGNMENT_CENTER)
		var pill := Panel.new()
		pill.size = Vector2(UI.S(64), UI.S(30))
		pill.position = Vector2(place.size.x / 2.0 + UI.S(34), UI.S(17))
		pill.add_theme_stylebox_override("panel", UI.box(Color(0, 0, 0, 0.18), int(UI.S(15))))
		pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		place.add_child(pill)
		UI.place_label(pill, UI.fl("%d ★" % it["cost"], UI.S(20), Color("#FFD36B")), Rect2(0, 0, UI.S(64), UI.S(30)), HORIZONTAL_ALIGNMENT_CENTER)
	else:
		UI.place_label(place, pl, Rect2(0, 0, place.size.x, UI.S(64)), HORIZONTAL_ALIGNMENT_CENTER)
	place.pressed.connect(_place)
	ui.add_child(place)
	var later := UI.link("Not now", Vector2(vp.x, UI.S(44)), UI.S(16))
	later.position = Vector2(0, cy + ch + UI.S(100))
	later.pressed.connect(func():
		Game.go("home"))
	ui.add_child(later)


func _select(i: int) -> void:
	style = i
	for k in cards.size():
		var on: bool = k == i
		var sb := UI.soft(Color.WHITE, UI.S(20), 5.0)
		if on:
			sb.set_border_width_all(int(UI.S(4)))
			sb.border_color = UI.CORAL
			sb.shadow_color = Color(0.91, 0.38, 0.24, 0.3)
		cards[k].add_theme_stylebox_override("panel", sb)
		for c in cards[k].get_children():
			if c.name == "check":
				c.queue_free()
		if on:
			var b := Panel.new()
			b.name = "check"
			b.size = Vector2(UI.S(24), UI.S(24))
			b.position = Vector2(cards[k].size.x - UI.S(18), -UI.S(6))
			b.add_theme_stylebox_override("panel", UI.box(UI.CORAL, int(UI.S(12))))
			cards[k].add_child(b)
			var ic := UI.icon_node("check", Color.WHITE, UI.S(13))
			ic.position = b.size / 2.0
			b.add_child(ic)
	room.preview_style = i
	room.refresh()


func _place() -> void:
	if not Game.place(rid, item_id, style):
		return
	Game.buzz(30)
	Game.play("place")
	room.preview_item = ""
	room.refresh()
	room.pop(item_id)
	_toast("Looks lovely!")
	await get_tree().create_timer(0.9).timeout
	if Game.room_complete(rid):
		Game.go("room_done")
		return
	_after_state()


func _toast(text: String) -> void:
	var w := UI.S(176)
	var p := Panel.new()
	p.size = Vector2(w, UI.S(50))
	p.position = Vector2((vp.x - w) / 2.0, UI.S(124))
	p.add_theme_stylebox_override("panel", UI.soft(Color.WHITE, UI.S(25), 8.0))
	add_child(p)
	UI.place_label(p, UI.fl(text, UI.S(22), UI.CORAL), Rect2(0, 0, w, UI.S(50)), HORIZONTAL_ALIGNMENT_CENTER)
	p.pivot_offset = p.size / 2.0
	p.scale = Vector2(0.6, 0.6)
	var tw := create_tween()
	tw.tween_property(p, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.0)
	tw.tween_property(p, "modulate:a", 0.0, 0.3)
	tw.finished.connect(p.queue_free)


func _after_state() -> void:
	_clear()
	var t2 := UI.S(520)
	UI.sheet(ui, vp, t2)
	var mx := UI.S(20)
	var cw := vp.x - mx * 2.0
	var total: int = Rooms.room(rid)["items"].size()
	var count: int = Game.placed_count(rid)
	UI.place_label(ui, UI.fl(Rooms.room(rid)["name"], UI.S(22)), Rect2(mx, t2 + UI.S(18), vp.x, UI.S(30)))
	UI.place_label(ui, UI.fl("%d of %d items" % [count, total], UI.S(14), UI.SAGE), Rect2(0, t2 + UI.S(22), vp.x - mx, UI.S(24)), HORIZONTAL_ALIGNMENT_RIGHT)
	var track := UI.panel(Vector2(cw, UI.S(10)), UI.SAND, int(UI.S(5)))
	track.position = Vector2(mx, t2 + UI.S(58))
	ui.add_child(track)
	var fill := UI.panel(Vector2(maxf(UI.S(10), cw * float(count) / float(total)), UI.S(10)), UI.SAGE, int(UI.S(5)))
	fill.position = track.position
	ui.add_child(fill)
	var nxt: String = Game.next_item(rid)
	var nit := Rooms.item(rid, nxt)
	var can: bool = Game.balance() >= nit["cost"]
	var row := Panel.new()
	row.size = Vector2(cw, UI.S(60))
	row.position = Vector2(mx, t2 + UI.S(84))
	row.add_theme_stylebox_override("panel", UI.soft(Color.WHITE, UI.S(20), 6.0))
	ui.add_child(row)
	UI.place_label(row, UI.fl("Next: %s" % nit["name"], UI.S(16)), Rect2(UI.S(14), UI.S(8), cw, UI.S(24)))
	UI.place_label(row, UI.label("You have enough stars" if can else "Play one more level to afford it", UI.S(12), UI.MUTED), Rect2(UI.S(14), UI.S(32), cw, UI.S(20)))
	UI.place_label(row, UI.fl("%d ★" % nit["cost"], UI.S(17), UI.PLUM), Rect2(0, 0, cw - UI.S(16), UI.S(60)), HORIZONTAL_ALIGNMENT_RIGHT)
	var go_next := UI.button("Place next" if can else "Play level %d" % Game.current, UI.SAGE if can else UI.CORAL, Vector2(cw, UI.S(66)), UI.S(26))
	go_next.position = Vector2(mx, t2 + UI.S(164))
	go_next.pressed.connect(func():
		if can:
			Game.place_item = nxt
			Game.go("place")
		else:
			Game.intro_from = "home"
			Game.go("level_intro"))
	ui.add_child(go_next)
	var home := UI.link("Back to room", Vector2(vp.x, UI.S(44)), UI.S(16))
	home.position = Vector2(0, t2 + UI.S(240))
	home.pressed.connect(func():
		Game.go("home"))
	ui.add_child(home)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Game.go("home")

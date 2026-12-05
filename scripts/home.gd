extends Node2D

const UI := preload("res://scripts/ui.gd")
const Rooms := preload("res://scripts/rooms.gd")
const Star := preload("res://scripts/star.gd")


func _ready() -> void:
	var vp := get_viewport_rect().size
	UI.setup(vp)
	var rid: String = Game.room_id
	var r := Rooms.room(rid)
	var room := UI.room(self, vp, rid, true)
	room.slot_pressed.connect(func(id: String):
		Game.place_item = id
		Game.go("place"))
	UI.star_chip(self, UI.P(16, 54), Game.balance())
	var gear := UI.ic_button(44)
	gear.position = Vector2(vp.x - UI.S(16 + 44), UI.S(54))
	var gi := UI.icon_node("gear", UI.PLUM, UI.S(22))
	gi.position = gear.size / 2.0
	gear.add_child(gi)
	gear.pressed.connect(func():
		Game.go("settings"))
	add_child(gear)

	var top := UI.S(488)
	UI.sheet(self, vp, top)
	var count: int = Game.placed_count(rid)
	var total: int = r["items"].size()
	var cx := UI.S(20)
	var cw := vp.x - cx * 2.0
	var card := Panel.new()
	card.size = Vector2(cw, UI.S(80))
	card.position = Vector2(cx, top + UI.S(20))
	card.add_theme_stylebox_override("panel", UI.soft(Color.WHITE, UI.S(20), 6.0))
	add_child(card)
	var head := "Empty room, 0 of %d items" % total if count == 0 else "%s, %d of %d items" % [r["name"], count, total]
	UI.place_label(card, UI.fl(head, UI.S(16)), Rect2(UI.S(14), UI.S(10), cw - UI.S(140), UI.S(22)))
	var track := UI.panel(Vector2(cw - UI.S(140), UI.S(9)), UI.SAND, int(UI.S(5)))
	track.position = Vector2(UI.S(14), UI.S(38))
	card.add_child(track)
	var fill := UI.panel(Vector2(maxf(UI.S(9), (cw - UI.S(140)) * float(count) / float(total)), UI.S(9)), UI.SAGE, int(UI.S(5)))
	fill.position = track.position
	card.add_child(fill)
	var nxt: String = Game.next_item(rid)
	var can := false
	var hint := "Win levels to earn stars, then furnish"
	if nxt == "":
		hint = "Room complete"
	else:
		var it := Rooms.item(rid, nxt)
		can = Game.balance() >= it["cost"]
		hint = "Next: %s, %d stars" % [it["name"], it["cost"]] if can else "Win levels to earn stars, then furnish"
	UI.place_label(card, UI.label(hint, UI.S(12), UI.MUTED), Rect2(UI.S(14), UI.S(52), cw - UI.S(140), UI.S(18)))
	var act := UI.button("View" if nxt == "" else "Decorate", UI.SAGE, Vector2(UI.S(104), UI.S(44)), UI.S(16))
	act.position = Vector2(cw - UI.S(104 + 14), UI.S(18))
	act.disabled = nxt != "" and not can
	act.pressed.connect(func():
		if nxt == "":
			Game.go("room_done")
		else:
			Game.place_item = nxt
			Game.go("place"))
	card.add_child(act)

	var play := UI.button("Play", UI.CORAL, Vector2(cw, UI.S(82)), UI.S(36))
	play.position = Vector2(cx, top + UI.S(120))
	var sub := UI.fl("Level %d" % Game.current, UI.S(14), Color(1, 1, 1, 0.95))
	UI.place_label(play, sub, Rect2(0, UI.S(52), cw, UI.S(20)), HORIZONTAL_ALIGNMENT_CENTER)
	play.add_theme_constant_override("outline_size", 0)
	play.text = ""
	var pl := UI.fl("Play", UI.S(34), Color.WHITE)
	UI.place_label(play, pl, Rect2(0, UI.S(8), cw, UI.S(44)), HORIZONTAL_ALIGNMENT_CENTER)
	play.pressed.connect(func():
		Game.intro_from = "home"
		Game.go("level_intro"))
	add_child(play)
	UI.nav_bar(self, vp, "Home", Callable(self, "_nav"))


func _nav(name: String) -> void:
	Game.go({"Levels": "map", "Rooms": "rooms"}.get(name, "home"))

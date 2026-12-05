extends SceneTree

const GameScript := preload("res://scripts/game.gd")
const Rooms := preload("res://scripts/rooms.gd")

var failures := 0


func check(cond: bool, label: String) -> void:
	if cond:
		print("PASS ", label)
	else:
		failures += 1
		printerr("FAIL ", label)


func _init() -> void:
	var g = GameScript.new()
	g.persist = false
	check(g.balance() == 0, "new game has 0 stars")
	check(not g.place("living", "sofa", 0), "cannot place without stars")
	g.stars = {1: 3}
	check(g.balance() == 3, "3 stars earned give balance 3")
	check(g.place("living", "sofa", 1), "sofa (3) is affordable with 3 stars")
	check(g.balance() == 0 and g.spent() == 3, "placing spends stars")
	check(g.placed["living"]["sofa"] == 1, "chosen style is stored")
	check(not g.place("living", "sofa", 0), "same item cannot be placed twice")
	check(g.next_item("living") == "rug", "next item follows list order")
	g.stars = {1: 3, 2: 3, 3: 3, 4: 3, 5: 3, 6: 3, 7: 3, 8: 3, 9: 3, 10: 3}
	for it in Rooms.ITEMS:
		g.place("living", it["id"], 0)
	check(g.room_complete("living"), "room completes when all items placed")
	var before: int = g.balance()
	g.claim_room("living")
	check(g.balance() == before + Rooms.room("living")["bonus"], "room bonus is paid")
	g.claim_room("living")
	check(g.balance() == before + Rooms.room("living")["bonus"], "room bonus is paid only once")
	var ok := true
	for it in Rooms.ITEMS:
		for i in it["styles"].size():
			if not ResourceLoader.exists(Rooms.art_path("living", it["id"], i)):
				ok = false
	check(ok, "every item style has art")
	var total := 0
	for it in Rooms.ITEMS:
		total += it["cost"]
	check(total <= 3 * GameScript.LEVEL_COUNT, "room can be finished before level 24 runs out")
	g.free()
	print("Failures: ", failures)
	quit(1 if failures > 0 else 0)

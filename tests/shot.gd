extends SceneTree

var scene_name := ""
var out := ""
var frames := 0
var setup := ""


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	scene_name = args[0]
	out = args[1]
	setup = args[2] if args.size() > 2 else ""
	var g = root.get_node("Game")
	g.persist = false
	if setup == "mid":
		g.stars = {1: 3, 2: 3, 3: 2}
		g.unlocked = 4
		g.current = 4
		g.placed = {"living": {"sofa": 0, "rug": 1}}
	elif setup in ["rich", "pause", "fail", "win"]:
		g.stars = {1: 3, 2: 3, 3: 2, 4: 3, 5: 3, 6: 3, 7: 2}
		g.unlocked = 8
		g.current = 8
		g.placed = {"living": {"sofa": 0, "rug": 1, "table": 0}}
	elif setup == "fresh":
		g.tutorial_done = false
	elif setup == "win":
		g.stars = {1: 3}
		g.current = 2
	elif setup == "full":
		g.stars = {1: 3}
		var d := {}
		for it in g.Rooms.ITEMS:
			d[it["id"]] = 0
		g.placed = {"living": d}
	elif setup == "place":
		g.stars = {1: 3, 2: 3}
		g.place_item = "sofa"
	change_scene_to_file("res://scenes/%s.tscn" % scene_name)


func _process(_d: float) -> bool:
	frames += 1
	if frames == 60 and setup in ["pause", "fail", "win"]:
		var sc = current_scene
		if setup == "pause":
			sc.call("_pause")
		elif setup == "fail":
			sc.set("ended", true)
			sc.call("_fail_card")
		else:
			sc.board.score = 4820
			sc.call("_win_sheet", 3, 3, true)
	if frames == 150:
		root.get_texture().get_image().save_png(out)
		quit()
	return false

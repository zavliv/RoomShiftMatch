extends SceneTree

const Board := preload("res://scripts/board.gd")

var failures := 0


func check(cond: bool, label: String) -> void:
	if cond:
		print("PASS ", label)
	else:
		failures += 1
		printerr("FAIL ", label)


func synced(b) -> bool:
	for r in b.ROWS:
		for c in b.COLS:
			var t = b.tiles[r][c]
			if t == null or t.type != b.engine.grid[r][c] or t.kind != b.engine.kind[r][c]:
				return false
			if t.position.distance_to(b._center(c, r)) > 0.5:
				return false
	return true


func _initialize() -> void:
	var b = Board.new()
	root.add_child(b)
	await process_frame
	await b.setup({"moves": 30, "types": 4, "seed": 1017, "collect": {0: 999}})
	check(synced(b), "tiles match engine after intro")

	var all_ok := true
	var done := 0
	for i in 8:
		var mv: Dictionary = b.engine.find_move()
		await b._request_swap(mv["a"], mv["b"])
		done += 1
		if not synced(b) or b.busy or not b.engine.find_groups().is_empty():
			all_ok = false
			break
	check(all_ok, "8 animated swaps keep tiles and engine in sync")
	check(b.moves == 30 - done, "each valid swap spends one move")
	check(b.score > 0, "score increased")

	var snap: Array = b.engine.snapshot()
	var bad := {}
	for r in b.ROWS:
		for c in b.COLS - 1:
			if bad.is_empty():
				var p := Vector2i(c, r)
				var q := Vector2i(c + 1, r)
				b.engine._swap_cells(p, q)
				var none: bool = b.engine.find_groups().is_empty() and b.engine._forced_for_swap(p, q).is_empty()
				b.engine._swap_cells(p, q)
				if none:
					bad = {"a": p, "b": q}
	if not bad.is_empty():
		var before: int = b.moves
		await b._request_swap(bad["a"], bad["b"])
		check(b.engine.snapshot() == snap and synced(b) and b.moves == before and not b.busy, "invalid swap bounces back and costs nothing")

	b.dragging = true
	b._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(not b.dragging, "touch state resets when the app loses focus")

	print("")
	print("Failures: ", failures)
	quit(1 if failures > 0 else 0)

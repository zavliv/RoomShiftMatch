extends SceneTree

const E := preload("res://scripts/match_engine.gd")

var failures := 0


func check(cond: bool, label: String) -> void:
	if cond:
		print("PASS ", label)
	else:
		failures += 1
		printerr("FAIL ", label)


func full(e) -> bool:
	for row in e.grid:
		for v in row:
			if v == E.EMPTY:
				return false
	return true


func pattern(w: int, h: int) -> Array:
	var rows: Array = []
	for r in h:
		var row: Array = []
		for c in w:
			row.append((r * 2 + c) % 3 + 1)
		rows.append(row)
	return rows


func _init() -> void:
	var ok := true
	for s in 50:
		var b = E.new(7, 8, 5, s)
		if not b.find_groups().is_empty() or not full(b) or b.find_move().is_empty():
			ok = false
	check(ok, "50 seeds give full, match-free, playable boards")

	var a = E.new(7, 8, 5, 3)
	var snap: Array = a.snapshot()
	check(not a.try_swap(Vector2i(0, 0), Vector2i(2, 0))["valid"], "non-adjacent swap is rejected")
	var mv: Dictionary = a.find_move()
	var found_bad := false
	for r in a.height:
		for c in a.width - 1:
			var p := Vector2i(c, r)
			var q := Vector2i(c + 1, r)
			a._swap_cells(p, q)
			var none: bool = a.find_groups().is_empty()
			a._swap_cells(p, q)
			if none and not found_bad:
				found_bad = true
				var res: Dictionary = a.try_swap(p, q)
				check(not res["valid"] and a.snapshot() == snap, "swap with no match is reverted")
	check(found_bad, "found a no-match swap to test")

	var m = E.new(5, 3, 5, 1)
	m.set_grid([[2, 3, 2, 3, 2], [0, 0, 1, 0, 3], [4, 2, 0, 4, 2]])
	var sw: Dictionary = m.try_swap(Vector2i(2, 1), Vector2i(2, 2))
	check(sw["valid"], "swap making a run of 4 is valid")
	var st: Dictionary = m.step(sw["swap"], sw["forced"])
	check(st["created"].size() == 1 and st["created"][0]["kind"] == E.LINE_V, "run of 4 creates a vertical line tile")
	check(st["cleared"].size() == 3, "run of 4 clears 3 and keeps the special")
	check(m.kind[1][2] == E.LINE_V, "special tile stays on the board")

	var f = E.new(5, 3, 5, 1)
	f.set_grid([[2, 3, 2, 3, 2], [0, 0, 1, 0, 0], [4, 2, 0, 4, 2]])
	var sw2: Dictionary = f.try_swap(Vector2i(2, 1), Vector2i(2, 2))
	var st2: Dictionary = f.step(sw2["swap"], sw2["forced"])
	check(st2["created"].size() == 1 and st2["created"][0]["kind"] == E.BOMB, "run of 5 creates a color bomb")

	var l = E.new(5, 5, 5, 1)
	var rows := pattern(5, 5)
	rows[2][0] = 0
	rows[2][1] = 0
	rows[2][2] = 0
	rows[0][2] = 0
	rows[1][2] = 0
	l.set_grid(rows)
	var st3: Dictionary = l.step()
	check(st3["created"].size() == 1 and st3["created"][0]["kind"] == E.BLAST, "L shape creates a blast tile")
	check(st3["cleared"].size() == 4, "L shape clears 4 and keeps the special")

	var line = E.new(5, 5, 5, 1)
	var rows2 := pattern(5, 5)
	rows2[1][0] = 0
	rows2[1][1] = 0
	rows2[1][2] = 0
	line.set_grid(rows2)
	line.kind[1][1] = E.LINE_H
	var st4: Dictionary = line.step()
	var row_empty := true
	for c in 5:
		if line.grid[1][c] != E.EMPTY:
			row_empty = false
	check(row_empty and st4["cleared"].size() == 5, "matching a line tile clears its whole row")

	var bomb = E.new(5, 5, 5, 1)
	bomb.set_grid(pattern(5, 5))
	bomb.grid[1][1] = 0
	bomb.kind[1][1] = E.BOMB
	var twos := 0
	for row in bomb.grid:
		for v in row:
			if v == 2:
				twos += 1
	var sw5: Dictionary = bomb.try_swap(Vector2i(1, 1), Vector2i(2, 1))
	check(sw5["valid"], "swapping a color bomb is always valid")
	var st5: Dictionary = bomb.step(sw5["swap"], sw5["forced"])
	check(st5["cleared"].size() == twos + 1, "color bomb clears every tile of the swapped type")

	var stable := true
	for s in 200:
		var t = E.new(7, 8, 5, 500 + s)
		for turn in 6:
			var mv2: Dictionary = t.find_move()
			if mv2.is_empty():
				break
			var sw3: Dictionary = t.try_swap(mv2["a"], mv2["b"])
			if not sw3["valid"]:
				stable = false
				break
			t.resolve_all(sw3["swap"], sw3["forced"])
			if not t.find_groups().is_empty() or not full(t):
				stable = false
				break
	check(stable, "200 seeds x 6 moves settle cleanly")

	print("")
	print("Failures: ", failures)
	quit(1 if failures > 0 else 0)

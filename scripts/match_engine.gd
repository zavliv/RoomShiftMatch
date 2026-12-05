extends RefCounted

const EMPTY := -1
const NONE := 0
const LINE_H := 1
const LINE_V := 2
const BLAST := 3
const BOMB := 4

var width: int
var height: int
var types: int
var grid: Array = []
var kind: Array = []
var rng := RandomNumberGenerator.new()


func _init(w: int = 7, h: int = 8, tile_types: int = 5, seed_value: int = 1) -> void:
	width = w
	height = h
	types = tile_types
	rng.seed = seed_value
	for attempt in 50:
		_fill_initial()
		if not find_move().is_empty():
			return


func reshuffle() -> void:
	for attempt in 50:
		_fill_initial()
		if not find_move().is_empty():
			return


func set_grid(rows: Array) -> void:
	grid = rows.duplicate(true)
	height = grid.size()
	width = grid[0].size()
	kind = []
	for r in height:
		var row: Array = []
		row.resize(width)
		row.fill(NONE)
		kind.append(row)


func snapshot() -> Array:
	return [grid.duplicate(true), kind.duplicate(true)]


func restore(snap: Array) -> void:
	grid = snap[0].duplicate(true)
	kind = snap[1].duplicate(true)


func is_adjacent(a: Vector2i, b: Vector2i) -> bool:
	return absi(a.x - b.x) + absi(a.y - b.y) == 1


func in_bounds(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < width and c.y < height


func _swap_cells(a: Vector2i, b: Vector2i) -> void:
	var t: int = grid[a.y][a.x]
	grid[a.y][a.x] = grid[b.y][b.x]
	grid[b.y][b.x] = t
	var k: int = kind[a.y][a.x]
	kind[a.y][a.x] = kind[b.y][b.x]
	kind[b.y][b.x] = k


func find_runs() -> Array:
	var runs: Array = []
	for r in height:
		var start := 0
		for c in range(1, width + 1):
			if c < width and grid[r][c] != EMPTY and grid[r][c] == grid[r][start]:
				continue
			if c - start >= 3 and grid[r][start] != EMPTY:
				var cells: Array[Vector2i] = []
				for k in range(start, c):
					cells.append(Vector2i(k, r))
				runs.append({"cells": cells, "type": grid[r][start], "horizontal": true})
			start = c
	for c in width:
		var start := 0
		for r in range(1, height + 1):
			if r < height and grid[r][c] != EMPTY and grid[r][c] == grid[start][c]:
				continue
			if r - start >= 3 and grid[start][c] != EMPTY:
				var cells: Array[Vector2i] = []
				for k in range(start, r):
					cells.append(Vector2i(c, k))
				runs.append({"cells": cells, "type": grid[start][c], "horizontal": false})
			start = r
	return runs


func find_groups() -> Array:
	var runs := find_runs()
	var parent: Array = []
	for i in runs.size():
		parent.append(i)
	for i in runs.size():
		for j in range(i + 1, runs.size()):
			if runs[i]["type"] != runs[j]["type"]:
				continue
			var shared := false
			for cell in runs[i]["cells"]:
				if cell in runs[j]["cells"]:
					shared = true
					break
			if shared:
				var a := _find(parent, i)
				var b := _find(parent, j)
				if a != b:
					parent[b] = a
	var by_root := {}
	for i in runs.size():
		var root := _find(parent, i)
		if not by_root.has(root):
			by_root[root] = {"runs": [], "type": runs[i]["type"]}
		by_root[root]["runs"].append(runs[i])
	var groups: Array = []
	for root in by_root:
		var g: Dictionary = by_root[root]
		var seen := {}
		var has_h := false
		var has_v := false
		var longest := 0
		var longest_run: Dictionary = g["runs"][0]
		for run in g["runs"]:
			if run["horizontal"]:
				has_h = true
			else:
				has_v = true
			if run["cells"].size() > longest:
				longest = run["cells"].size()
				longest_run = run
			for cell in run["cells"]:
				seen[cell] = true
		var special := NONE
		if longest >= 5:
			special = BOMB
		elif has_h and has_v:
			special = BLAST
		elif longest == 4:
			special = LINE_V if longest_run["horizontal"] else LINE_H
		var cells: Array[Vector2i] = []
		for cell in seen:
			cells.append(cell)
		groups.append({"cells": cells, "type": g["type"], "special": special, "anchor": longest_run["cells"][longest_run["cells"].size() / 2]})
	return groups


func _find(parent: Array, i: int) -> int:
	while parent[i] != i:
		parent[i] = parent[parent[i]]
		i = parent[i]
	return i


func _forced_for_swap(a: Vector2i, b: Vector2i) -> Dictionary:
	var forced := {}
	var ka: int = kind[a.y][a.x]
	var kb: int = kind[b.y][b.x]
	if ka == NONE and kb == NONE:
		return forced
	if ka == BOMB:
		forced[a] = grid[b.y][b.x] if kb == NONE else _most_common()
	if kb == BOMB:
		forced[b] = grid[a.y][a.x] if ka == NONE else _most_common()
	if ka != NONE and kb != NONE:
		forced[a] = forced.get(a, -1)
		forced[b] = forced.get(b, -1)
	return forced


func _most_common() -> int:
	var counts := {}
	for r in height:
		for c in width:
			counts[grid[r][c]] = counts.get(grid[r][c], 0) + 1
	var best := 0
	var best_n := -1
	for t in counts:
		if counts[t] > best_n:
			best_n = counts[t]
			best = t
	return best


func try_swap(a: Vector2i, b: Vector2i) -> Dictionary:
	if not in_bounds(a) or not in_bounds(b) or not is_adjacent(a, b):
		return {"valid": false}
	if grid[a.y][a.x] == EMPTY or grid[b.y][b.x] == EMPTY:
		return {"valid": false}
	_swap_cells(a, b)
	var forced := _forced_for_swap(a, b)
	if forced.is_empty() and find_groups().is_empty():
		_swap_cells(a, b)
		return {"valid": false}
	return {"valid": true, "swap": [a, b], "forced": forced}


func step(swap: Array = [], forced: Dictionary = {}) -> Dictionary:
	var groups := find_groups()
	if groups.is_empty() and forced.is_empty():
		return {}
	var clear := {}
	var created: Array = []
	var keep := {}
	for g in groups:
		for cell in g["cells"]:
			clear[cell] = true
		if g["special"] != NONE:
			var at: Vector2i = g["anchor"]
			for cell in swap:
				if cell in g["cells"]:
					at = cell
					break
			created.append({"cell": at, "kind": g["special"], "type": g["type"]})
			keep[at] = true
	var bomb_target := {}
	for cell in forced:
		clear[cell] = true
		bomb_target[cell] = forced[cell]
	var queue: Array = clear.keys()
	var done := {}
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		if done.has(cell):
			continue
		done[cell] = true
		var k: int = kind[cell.y][cell.x]
		if k == NONE:
			continue
		for extra in _effect_cells(cell, k, bomb_target.get(cell, grid[cell.y][cell.x])):
			if not clear.has(extra):
				clear[extra] = true
				queue.append(extra)
	var cleared: Array[Vector2i] = []
	var cleared_types := {}
	for cell in clear:
		if keep.has(cell):
			continue
		if grid[cell.y][cell.x] == EMPTY:
			continue
		cleared.append(cell)
		cleared_types[grid[cell.y][cell.x]] = cleared_types.get(grid[cell.y][cell.x], 0) + 1
	for cell in cleared:
		grid[cell.y][cell.x] = EMPTY
		kind[cell.y][cell.x] = NONE
	for c in created:
		kind[c["cell"].y][c["cell"].x] = c["kind"]
	return {"cleared": cleared, "created": created, "cleared_types": cleared_types, "forced": not forced.is_empty()}


func _effect_cells(cell: Vector2i, k: int, target: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	match k:
		LINE_H:
			for c in width:
				out.append(Vector2i(c, cell.y))
		LINE_V:
			for r in height:
				out.append(Vector2i(cell.x, r))
		BLAST:
			for dy in range(-2, 3):
				for dx in range(-2, 3):
					var p := cell + Vector2i(dx, dy)
					if in_bounds(p):
						out.append(p)
		BOMB:
			for r in height:
				for c in width:
					if grid[r][c] == target:
						out.append(Vector2i(c, r))
	return out


func apply_gravity() -> Array:
	var moves: Array = []
	for c in width:
		var write := height - 1
		for r in range(height - 1, -1, -1):
			if grid[r][c] != EMPTY:
				if write != r:
					grid[write][c] = grid[r][c]
					kind[write][c] = kind[r][c]
					grid[r][c] = EMPTY
					kind[r][c] = NONE
					moves.append({"from": Vector2i(c, r), "to": Vector2i(c, write)})
				write -= 1
	return moves


func refill() -> Array[Vector2i]:
	var filled: Array[Vector2i] = []
	for r in height:
		for c in width:
			if grid[r][c] == EMPTY:
				grid[r][c] = rng.randi_range(0, types - 1)
				kind[r][c] = NONE
				filled.append(Vector2i(c, r))
	return filled


func resolve_all(first_swap: Array = [], first_forced: Dictionary = {}) -> Dictionary:
	var steps := 0
	var cleared_total := 0
	var types_total := {}
	var swap := first_swap
	var forced := first_forced
	while true:
		var s := step(swap, forced)
		if s.is_empty():
			break
		swap = []
		forced = {}
		steps += 1
		cleared_total += s["cleared"].size()
		for t in s["cleared_types"]:
			types_total[t] = types_total.get(t, 0) + s["cleared_types"][t]
		apply_gravity()
		refill()
	return {"steps": steps, "cleared": cleared_total, "types": types_total}


func find_move() -> Dictionary:
	for r in height:
		for c in width:
			for d in [Vector2i(1, 0), Vector2i(0, 1)]:
				var a := Vector2i(c, r)
				var b: Vector2i = a + d
				if not in_bounds(b):
					continue
				_swap_cells(a, b)
				var ok := not _forced_for_swap(a, b).is_empty() or not find_groups().is_empty()
				_swap_cells(a, b)
				if ok:
					return {"a": a, "b": b}
	return {}


func _fill_initial() -> void:
	grid = []
	kind = []
	for r in height:
		var row: Array = []
		row.resize(width)
		row.fill(EMPTY)
		grid.append(row)
		var krow: Array = []
		krow.resize(width)
		krow.fill(NONE)
		kind.append(krow)
	for r in height:
		for c in width:
			var t := rng.randi_range(0, types - 1)
			while _would_match(r, c, t):
				t = rng.randi_range(0, types - 1)
			grid[r][c] = t


func _would_match(r: int, c: int, t: int) -> bool:
	if c >= 2 and grid[r][c - 1] == t and grid[r][c - 2] == t:
		return true
	if r >= 2 and grid[r - 1][c] == t and grid[r - 2][c] == t:
		return true
	return false

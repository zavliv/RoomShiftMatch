extends SceneTree

const E := preload("res://scripts/match_engine.gd")
const GameScript := preload("res://scripts/game.gd")


func valid_moves(e) -> Array:
	var out: Array = []
	for r in e.height:
		for c in e.width:
			for d in [Vector2i(1, 0), Vector2i(0, 1)]:
				var a := Vector2i(c, r)
				var b: Vector2i = a + d
				if not e.in_bounds(b):
					continue
				e._swap_cells(a, b)
				var ok: bool = not e._forced_for_swap(a, b).is_empty() or not e.find_groups().is_empty()
				e._swap_cells(a, b)
				if ok:
					out.append([a, b])
	return out


func play(e, cfg: Dictionary, greedy: bool, pick: RandomNumberGenerator) -> bool:
	var score := 0
	var collected := {}
	for turn in cfg["moves"]:
		var moves := valid_moves(e)
		if moves.is_empty():
			e.reshuffle()
			moves = valid_moves(e)
			if moves.is_empty():
				return false
		var chosen: Array = moves[pick.randi() % moves.size()]
		if greedy:
			var best := -1
			for mv in moves:
				var snap: Array = e.snapshot()
				var st: int = e.rng.state
				var sw: Dictionary = e.try_swap(mv[0], mv[1])
				var res: Dictionary = e.resolve_all(sw["swap"], sw["forced"])
				var val: int = res["cleared"]
				e.restore(snap)
				e.rng.state = st
				if val > best:
					best = val
					chosen = mv
		var sw2: Dictionary = e.try_swap(chosen[0], chosen[1])
		var steps := 0
		var swap: Array = sw2["swap"]
		var forced: Dictionary = sw2["forced"]
		while true:
			var s: Dictionary = e.step(swap, forced)
			swap = []
			forced = {}
			if s.is_empty():
				break
			steps += 1
			score += s["cleared"].size() * 10 * steps
			for t in s["cleared_types"]:
				collected[t] = collected.get(t, 0) + s["cleared_types"][t]
			e.apply_gravity()
			e.refill()
		var ok: bool = score >= cfg.get("score", 0)
		for t in cfg.get("collect", {}):
			if collected.get(t, 0) < cfg["collect"][t]:
				ok = false
		if ok:
			return true
	return false


func _initialize() -> void:
	var g = GameScript.new()
	var pick := RandomNumberGenerator.new()
	pick.seed = 7
	for i in range(1, GameScript.LEVEL_COUNT + 1):
		var cfg: Dictionary = g.level(i)
		var rnd := 0
		var gre := 0
		var runs := 12
		for s in runs:
			var e = E.new(7, 8, cfg["types"], cfg["seed"] + s * 31)
			if play(e, cfg, false, pick):
				rnd += 1
			var e2 = E.new(7, 8, cfg["types"], cfg["seed"] + s * 31)
			if play(e2, cfg, true, pick):
				gre += 1
		print("level %2d  types %d  moves %2d  random %3d%%  greedy %3d%%  goal %s" % [i, cfg["types"], cfg["moves"], rnd * 100 / runs, gre * 100 / runs, str(cfg.get("collect", cfg.get("score")))])
	g.free()
	quit(0)

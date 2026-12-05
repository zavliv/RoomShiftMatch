extends Node

const SAVE_PATH := "user://save.cfg"
const Rooms := preload("res://scripts/rooms.gd")
const LEVEL_COUNT := 60

var stars := {}
var unlocked := 1
var sound := true
var current := 1
var bonus := 0
var placed := {}
var badges: Array = []
var tutorial_done := false
var persist := true
var boosters := {"hammer": 2, "shuffle": 1, "hint": 3}
var intro_from := "home"
var music := true
var sfx := true
var reduce_motion := false
var extra_spent := 0
var intro_seen := false
var room_id := "living"
var place_item := ""

var _fade: ColorRect
var _sounds := {}
var _players: Array = []
var _music: AudioStreamPlayer
var _busy := false


func _ready() -> void:
	_load()
	_build_audio()
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	_fade = ColorRect.new()
	_fade.color = Color("#FFF1DC")
	_fade.modulate.a = 0.0
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_fade)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)


func level(i: int) -> Dictionary:
	var k := minf(i, 24.0) + maxf(0.0, i - 24.0) * 0.18
	var types := 4 if i <= 3 else (5 if i <= 10 else 6)
	var cfg := {"types": types, "moves": maxi(19, 26 - int(k * 0.3)) + maxi(0, (i - 24) / 12), "seed": 1000 + i * 17}
	var a := i % types
	var b := (i + 2) % types
	match i % 3:
		1:
			cfg["collect"] = {a: 8 + int(k * 1.1)}
		2:
			cfg["score"] = 900 + int(k * 130)
		0:
			cfg["collect"] = {a: 6 + int(k * 0.7), b: 5 + int(k * 0.7)}
	return cfg


func stars_for(level_no: int) -> int:
	return stars.get(level_no, 0)


func complete(level_no: int, earned: int) -> void:
	stars[level_no] = maxi(stars.get(level_no, 0), earned)
	unlocked = maxi(unlocked, mini(level_no + 1, LEVEL_COUNT))
	current = mini(level_no + 1, LEVEL_COUNT)
	_save()


func total_stars() -> int:
	var n := 0
	for k in stars:
		n += stars[k]
	return n


func balance() -> int:
	return total_stars() + bonus - spent() - extra_spent


func spend(n: int) -> bool:
	if balance() < n:
		return false
	extra_spent += n
	_save()
	return true


func use_booster(kind: String) -> bool:
	if boosters.get(kind, 0) <= 0:
		return false
	boosters[kind] -= 1
	_save()
	return true


func add_booster(kind: String, n: int) -> void:
	boosters[kind] = boosters.get(kind, 0) + n
	_save()


func room_unlocked(rid: String) -> bool:
	return total_stars() >= Rooms.room(rid)["needs"]


func set_flag(key: String, value: bool) -> void:
	set(key, value)
	_save()
	if key == "music":
		refresh_music()


func reset_progress() -> void:
	stars = {}
	unlocked = 1
	current = 1
	bonus = 0
	placed = {}
	badges = []
	tutorial_done = false
	boosters = {"hammer": 2, "shuffle": 1, "hint": 3}
	extra_spent = 0
	room_id = "living"
	_save()


func spent() -> int:
	var n := 0
	for rid in placed:
		for iid in placed[rid]:
			n += Rooms.item(rid, iid).get("cost", 0)
	return n


func placed_in(rid: String) -> Dictionary:
	return placed.get(rid, {})


func is_placed(rid: String, iid: String) -> bool:
	return placed_in(rid).has(iid)


func next_item(rid: String) -> String:
	for it in Rooms.room(rid)["items"]:
		if not is_placed(rid, it["id"]):
			return it["id"]
	return ""


func placed_count(rid: String) -> int:
	return placed_in(rid).size()


func room_complete(rid: String) -> bool:
	return placed_count(rid) >= Rooms.room(rid)["items"].size()


func place(rid: String, iid: String, style: int) -> bool:
	var it := Rooms.item(rid, iid)
	if it.is_empty() or is_placed(rid, iid) or balance() < it["cost"]:
		return false
	if not placed.has(rid):
		placed[rid] = {}
	placed[rid][iid] = style
	_save()
	return true


func claim_room(rid: String) -> void:
	var r := Rooms.room(rid)
	if r["badge"] in badges:
		return
	badges.append(r["badge"])
	bonus += r["bonus"]
	_save()


func finish_tutorial() -> void:
	tutorial_done = true
	_save()


func set_sound(on: bool) -> void:
	sound = on
	_save()


func buzz(ms: int) -> void:
	if sound:
		Input.vibrate_handheld(ms)


func go(scene: String) -> void:
	if _busy:
		return
	_busy = true
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var tw := create_tween()
	tw.tween_property(_fade, "modulate:a", 1.0, 0.18)
	await tw.finished
	get_tree().change_scene_to_file("res://scenes/%s.tscn" % scene)
	await get_tree().process_frame
	await get_tree().process_frame
	var tw2 := create_tween()
	tw2.tween_property(_fade, "modulate:a", 0.0, 0.22)
	await tw2.finished
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false


func _save() -> void:
	var cf := ConfigFile.new()
	cf.set_value("progress", "stars", stars)
	cf.set_value("progress", "unlocked", unlocked)
	cf.set_value("progress", "current", current)
	cf.set_value("progress", "bonus", bonus)
	cf.set_value("progress", "placed", placed)
	cf.set_value("progress", "badges", badges)
	cf.set_value("progress", "tutorial_done", tutorial_done)
	cf.set_value("progress", "boosters", boosters)
	cf.set_value("progress", "extra_spent", extra_spent)
	cf.set_value("settings", "sound", sound)
	cf.set_value("settings", "music", music)
	cf.set_value("settings", "sfx", sfx)
	cf.set_value("settings", "reduce_motion", reduce_motion)
	if persist:
		cf.save(SAVE_PATH)


func _load() -> void:
	var cf := ConfigFile.new()
	if cf.load(SAVE_PATH) != OK:
		return
	stars = cf.get_value("progress", "stars", {})
	unlocked = cf.get_value("progress", "unlocked", 1)
	current = cf.get_value("progress", "current", 1)
	bonus = cf.get_value("progress", "bonus", 0)
	placed = cf.get_value("progress", "placed", {})
	badges = cf.get_value("progress", "badges", [])
	tutorial_done = cf.get_value("progress", "tutorial_done", false)
	boosters = cf.get_value("progress", "boosters", boosters)
	extra_spent = cf.get_value("progress", "extra_spent", 0)
	music = cf.get_value("settings", "music", true)
	sfx = cf.get_value("settings", "sfx", true)
	reduce_motion = cf.get_value("settings", "reduce_motion", false)
	sound = cf.get_value("settings", "sound", true)


func _wave(notes: Array, step: float, dur: float, vol: float, decay: float) -> AudioStreamWAV:
	var rate := 22050
	var total := int(rate * (step * (notes.size() - 1) + dur))
	var buf := PackedFloat32Array()
	buf.resize(total)
	for ni in notes.size():
		var f: float = notes[ni]
		var start := int(rate * step * ni)
		var n := int(rate * dur)
		for i in n:
			if start + i >= total:
				break
			var t := float(i) / rate
			buf[start + i] += sin(TAU * f * t) * exp(-decay * t) * vol
	var data := PackedByteArray()
	data.resize(total * 2)
	for i in total:
		data.encode_s16(i * 2, int(clampf(buf[i], -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.data = data
	return w


func _build_audio() -> void:
	_sounds["pop"] = _wave([784.0, 1175.0], 0.04, 0.16, 0.35, 12.0)
	_sounds["swap"] = _wave([392.0], 0.0, 0.1, 0.3, 14.0)
	_sounds["win"] = _wave([523.0, 659.0, 784.0, 1047.0], 0.12, 0.5, 0.3, 4.0)
	_sounds["place"] = _wave([392.0, 494.0, 587.0, 784.0], 0.07, 0.4, 0.3, 6.0)
	_sounds["fail"] = _wave([294.0, 247.0], 0.16, 0.45, 0.3, 5.0)
	_sounds["tap"] = _wave([660.0], 0.0, 0.07, 0.25, 18.0)
	for i in 4:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	var m := _wave([261.6, 329.6, 392.0, 329.6, 440.0, 392.0, 329.6, 293.7, 261.6, 329.6, 392.0, 523.3, 440.0, 392.0, 329.6, 293.7], 0.5, 2.4, 0.1, 1.6)
	m.loop_mode = AudioStreamWAV.LOOP_FORWARD
	m.loop_begin = 0
	m.loop_end = m.data.size() / 2
	_music = AudioStreamPlayer.new()
	_music.stream = m
	_music.volume_db = -6.0
	add_child(_music)
	refresh_music()


func refresh_music() -> void:
	if music and not _music.playing:
		_music.play()
	elif not music and _music.playing:
		_music.stop()


func play(name: String) -> void:
	if not sfx or not _sounds.has(name):
		return
	for p in _players:
		if not p.playing:
			p.stream = _sounds[name]
			p.play()
			return

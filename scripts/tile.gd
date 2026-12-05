extends Node2D

const MAIN := [Color("#EE7C93"), Color("#5FA8D0"), Color("#F2B233"), Color("#6FB070"), Color("#F0A06A"), Color("#B7A3D9")]
const BAND := Color("#E8603E")
const BAND_DARK := Color("#B94526")
const GOLD := Color("#FFD36B")

static var _cache := {}

var type := 0
var kind := 0
var tile_size := 80.0
var selected := false:
	set(v):
		selected = v
		queue_redraw()
var _t := randf() * 6.0


static func texture_for(t: int) -> Texture2D:
	if not _cache.has(t):
		_cache[t] = load("res://art/tiles/t%d.svg" % t)
	return _cache[t]


func set_kind(k: int) -> void:
	kind = k
	queue_redraw()


func stop_special_motion() -> void:
	rotation = 0.0
	kind = 0


func _process(delta: float) -> void:
	if kind != 0:
		_t += delta
		rotation = sin(_t * 4.0) * 0.05
		if kind == 3 or kind == 4:
			queue_redraw()


func _star(r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2.0 + TAU * float(i) / 10.0
		pts.append(Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r * 0.5))
	return pts


func _band(h: float, horizontal: bool) -> void:
	var w := h * 1.84
	var th := h * 0.34
	var r := Rect2(-w / 2.0, -th / 2.0, w, th)
	var tri_a := PackedVector2Array([Vector2(-w / 2.0 + th * 0.9, 0), Vector2(-w / 2.0 + th * 0.2, -th * 0.28), Vector2(-w / 2.0 + th * 0.2, th * 0.28)])
	var tri_b := PackedVector2Array([Vector2(w / 2.0 - th * 0.9, 0), Vector2(w / 2.0 - th * 0.2, -th * 0.28), Vector2(w / 2.0 - th * 0.2, th * 0.28)])
	if not horizontal:
		draw_set_transform(Vector2.ZERO, PI / 2.0)
	draw_style_box(UI.box(BAND_DARK, int(th * 0.5)), Rect2(r.position + Vector2(0, 4), r.size))
	draw_style_box(UI.box(BAND, int(th * 0.5)), r)
	for i in range(-2, 3):
		draw_circle(Vector2(i * th * 0.5, 0), th * 0.07, Color(1, 1, 1, 0.85))
	draw_colored_polygon(tri_a, Color.WHITE)
	draw_colored_polygon(tri_b, Color.WHITE)
	draw_set_transform(Vector2.ZERO, 0.0)


func _draw() -> void:
	var h := tile_size / 2.0
	var rect := Rect2(-h, -h, tile_size, tile_size)
	if kind == 3:
		var pts := PackedVector2Array()
		var pulse := 1.0 + 0.06 * sin(_t * 6.0)
		for i in 20:
			var a := TAU * float(i) / 20.0
			pts.append(Vector2(cos(a), sin(a)) * h * (1.18 if i % 2 == 0 else 0.86) * pulse)
		draw_colored_polygon(pts, Color(1.0, 0.83, 0.42, 0.95))
	if kind == 4:
		draw_circle(Vector2(0, 4), h * 0.96, Color(0.29, 0.23, 0.31, 0.2))
		draw_circle(Vector2.ZERO, h * 0.94, Color("#E6D6BD"))
		draw_circle(Vector2.ZERO, h * 0.86, Color.WHITE)
		for i in 6:
			var a := TAU * float(i) / 6.0 + _t * 0.8
			draw_circle(Vector2(cos(a), sin(a)) * h * 0.6, h * 0.17, MAIN[i])
		draw_colored_polygon(_star(h * 0.4), BUTTER_C)
		return
	draw_texture_rect(texture_for(type), rect, false)
	match kind:
		1:
			_band(h, true)
		2:
			_band(h, false)
		3:
			draw_circle(Vector2(h * 0.62, -h * 0.62), h * 0.2, BAND)
			draw_circle(Vector2(h * 0.34, -h * 0.7), h * 0.14, BAND)
			draw_circle(Vector2(h * 0.62, -h * 0.62), h * 0.07, BAND_DARK)
	if selected:
		var ring := StyleBoxFlat.new()
		ring.bg_color = Color(1, 1, 1, 0.0)
		ring.border_color = Color("#F07A55")
		ring.set_border_width_all(6)
		ring.set_corner_radius_all(int(tile_size * 0.26))
		draw_style_box(ring, rect.grow(2.0))


const BUTTER_C := Color("#F2B233")
const UI := preload("res://scripts/ui.gd")

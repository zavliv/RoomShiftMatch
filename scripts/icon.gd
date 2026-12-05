extends Node2D

var kind := "back"
var color := Color("#4A3A4F")
var size := 24.0


func _s(pts: Array, k: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in pts:
		out.append(p * k)
	return out


func _ready() -> void:
	queue_redraw()


func _draw() -> void:
	var k := size / 24.0
	var w := 2.4 * k
	var c := color
	match kind:
		"back":
			draw_polyline(_s([Vector2(3, -8), Vector2(-4, 0), Vector2(3, 8)], k), c, w * 1.2, true)
		"close":
			draw_line(Vector2(-6, -6) * k, Vector2(6, 6) * k, c, w * 1.2, true)
			draw_line(Vector2(6, -6) * k, Vector2(-6, 6) * k, c, w * 1.2, true)
		"home":
			draw_polyline(_s([Vector2(-8, -1), Vector2(0, -8), Vector2(8, -1), Vector2(8, 8), Vector2(-8, 8), Vector2(-8, -1)], k), c, w, true)
			draw_polyline(_s([Vector2(-2, 8), Vector2(-2, 2), Vector2(2, 2), Vector2(2, 8)], k), c, w, true)
		"map":
			draw_polyline(_s([Vector2(-3, -8), Vector2(-9, -6), Vector2(-9, 8), Vector2(-3, 6), Vector2(3, 8), Vector2(9, 6), Vector2(9, -8), Vector2(3, -6), Vector2(-3, -8)], k), c, w, true)
			draw_line(Vector2(-3, -8) * k, Vector2(-3, 6) * k, c, w, true)
			draw_line(Vector2(3, -6) * k, Vector2(3, 8) * k, c, w, true)
		"sofa":
			draw_rect(Rect2(Vector2(-8, -2) * k, Vector2(16, 9) * k), c, false, w)
			draw_polyline(_s([Vector2(-6, -2), Vector2(-6, -6), Vector2(-4, -8), Vector2(4, -8), Vector2(6, -6), Vector2(6, -2)], k), c, w, true)
			draw_line(Vector2(-6, 7) * k, Vector2(-6, 9) * k, c, w, true)
			draw_line(Vector2(6, 7) * k, Vector2(6, 9) * k, c, w, true)
		"gear":
			draw_arc(Vector2.ZERO, 3.2 * k, 0, TAU, 20, c, w, true)
			for i in 8:
				var a := TAU * i / 8.0
				draw_line(Vector2(cos(a), sin(a)) * 6.5 * k, Vector2(cos(a), sin(a)) * 9.5 * k, c, w, true)
		"pause":
			draw_rect(Rect2(Vector2(-6, -7) * k, Vector2(4, 14) * k), c)
			draw_rect(Rect2(Vector2(2, -7) * k, Vector2(4, 14) * k), c)
		"lock":
			draw_rect(Rect2(Vector2(-6, -1) * k, Vector2(12, 9) * k), c, false, w)
			draw_arc(Vector2(0, -2) * k, 4 * k, PI, TAU, 12, c, w, true)
		"check":
			draw_polyline(_s([Vector2(-6, 0), Vector2(-2, 5), Vector2(7, -5)], k), c, w * 1.3, true)
		"hammer":
			draw_rect(Rect2(Vector2(-8, -8) * k, Vector2(14, 7) * k), c)
			draw_line(Vector2(-1, -1) * k, Vector2(-1, 9) * k, c, 4 * k, true)
		"shuffle":
			draw_polyline(_s([Vector2(-8, -5), Vector2(-3, -5), Vector2(3, 5), Vector2(8, 5)], k), c, w, true)
			draw_polyline(_s([Vector2(-8, 5), Vector2(-3, 5), Vector2(3, -5), Vector2(8, -5)], k), c, w, true)
			draw_colored_polygon(_s([Vector2(9, -5), Vector2(5, -8), Vector2(5, -2)], k), c)
			draw_colored_polygon(_s([Vector2(9, 5), Vector2(5, 2), Vector2(5, 8)], k), c)
		"bulb":
			draw_arc(Vector2(0, -2) * k, 6 * k, 0, TAU, 20, c, w, true)
			draw_line(Vector2(-3, 7) * k, Vector2(3, 7) * k, c, w, true)
			draw_line(Vector2(-2, 10) * k, Vector2(2, 10) * k, c, w, true)
		"sound":
			draw_colored_polygon(_s([Vector2(-8, -3), Vector2(-4, -3), Vector2(1, -8), Vector2(1, 8), Vector2(-4, 3), Vector2(-8, 3)], k), c)
			draw_arc(Vector2(2, 0) * k, 5 * k, -0.9, 0.9, 10, c, w, true)
		"music":
			draw_line(Vector2(3, -8) * k, Vector2(3, 5) * k, c, w, true)
			draw_line(Vector2(3, -8) * k, Vector2(8, -6) * k, c, w, true)
			draw_circle(Vector2(0, 6) * k, 3.2 * k, c)

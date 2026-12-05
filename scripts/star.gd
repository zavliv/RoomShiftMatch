extends Node2D

var filled := true:
	set(v):
		filled = v
		queue_redraw()
var radius := 30.0


func _draw() -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2.0 + TAU * float(i) / 10.0
		var r := radius if i % 2 == 0 else radius * 0.5
		pts.append(Vector2(cos(a), sin(a)) * r)
	if filled:
		draw_colored_polygon(pts, Color("#F2B233"))
		var inner := PackedVector2Array()
		for p in pts:
			inner.append(p * 0.7 + Vector2(0, -radius * 0.04))
		draw_colored_polygon(inner, Color("#FFD36B"))
	else:
		draw_colored_polygon(pts, Color("#E8D9BF"))
	pts.append(pts[0])
	draw_polyline(pts, Color("#C98A12") if filled else Color("#D2BF9E"), 3.0, true)

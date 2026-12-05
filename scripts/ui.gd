extends RefCounted

const CREAM := Color("#FFF9EF")
const CREAM2 := Color("#FFF1DC")
const SAND := Color("#F1E4CF")
const PLUM := Color("#4A3A4F")
const MUTED := Color("#8D7A83")
const FAINT := Color("#B7A5AE")
const CORAL := Color("#F07A55")
const CORAL_TOP := Color("#FF9A78")
const CORAL_EDGE := Color("#B94526")
const SAGE := Color("#6DB880")
const SAGE_TOP := Color("#9BD6A6")
const SAGE_EDGE := Color("#357A4C")
const TEAL := Color("#3F8F8A")
const TEAL_TOP := Color("#6FBBB5")
const TEAL_EDGE := Color("#2B6663")
const BUTTER := Color("#F2B233")
const WOOD := Color("#B9814F")
const WALL := Color("#C4DDC9")
const FLOOR := Color("#D49C68")

const GREEN := SAGE
const ORANGE := CORAL
const BLUE := TEAL
const RED := CORAL
const INK := PLUM

static var u := 1.846
static var _f_display: FontVariation
static var _f_body: FontVariation


static func setup(vp: Vector2) -> void:
	u = vp.x / 390.0


static func S(n: float) -> float:
	return n * u


static func P(x: float, y: float) -> Vector2:
	return Vector2(x, y) * u


static func display_font() -> FontVariation:
	if _f_display == null:
		_f_display = FontVariation.new()
		_f_display.base_font = load("res://art/fonts/Fredoka.ttf")
		_f_display.variation_opentype = {_tag("wght"): 600}
	return _f_display


static func body_font() -> FontVariation:
	if _f_body == null:
		_f_body = FontVariation.new()
		_f_body.base_font = load("res://art/fonts/Nunito.ttf")
		_f_body.variation_opentype = {_tag("wght"): 800}
	return _f_body


static func _tag(t: String) -> int:
	return TextServerManager.get_primary_interface().name_to_tag(t)


static func box(color: Color, radius: int, border: Color = Color(0, 0, 0, 0), bottom: int = 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radius)
	if bottom > 0:
		s.border_width_bottom = bottom
		s.border_color = border
	return s


static func soft(color: Color, radius: float, shadow: float = 5.0) -> StyleBoxFlat:
	var s := box(color, int(radius))
	s.shadow_color = Color(0.29, 0.23, 0.31, 0.2)
	s.shadow_size = int(S(shadow))
	s.shadow_offset = Vector2(0, S(shadow * 0.4))
	return s


static func darker(c: Color, amount: float = 0.22) -> Color:
	return c.darkened(amount)


static func label(text: String, size: float, color: Color = PLUM, display: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", display_font() if display else body_font())
	l.add_theme_font_size_override("font_size", int(size))
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func fl(text: String, size: float, color: Color = PLUM) -> Label:
	return label(text, size, color, true)


static func place_label(parent: Node, l: Label, rect: Rect2, h_align := HORIZONTAL_ALIGNMENT_LEFT, v_align := VERTICAL_ALIGNMENT_CENTER) -> Label:
	l.position = rect.position
	l.size = rect.size
	l.horizontal_alignment = h_align
	l.vertical_alignment = v_align
	parent.add_child(l)
	return l


static func _grad_btn(b: Button, top: Color, mid: Color, edge: Color, radius: int, depth: float) -> void:
	var d := int(S(depth))
	for key in ["normal", "hover", "focus"]:
		var s := box(mid, radius, edge, d)
		s.shadow_color = Color(edge.r, edge.g, edge.b, 0.3)
		s.shadow_size = int(S(10))
		s.shadow_offset = Vector2(0, S(8))
		b.add_theme_stylebox_override(key, s)
	var p := box(mid, radius, edge, int(S(2)))
	p.content_margin_top = S(3)
	b.add_theme_stylebox_override("pressed", p)
	var off := box(Color("#DDD2C1"), radius, Color("#C2B6A2"), d)
	b.add_theme_stylebox_override("disabled", off)
	var gloss := Panel.new()
	gloss.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gs := StyleBoxFlat.new()
	gs.bg_color = Color(1, 1, 1, 0.2)
	gs.corner_radius_top_left = radius
	gs.corner_radius_top_right = radius
	gs.corner_radius_bottom_left = radius
	gs.corner_radius_bottom_right = radius
	gloss.add_theme_stylebox_override("panel", gs)
	gloss.position = Vector2(S(3), S(3))
	gloss.size = Vector2(b.size.x - S(6), b.size.y * 0.46)
	b.add_child(gloss)
	b.move_child(gloss, 0)


static func button(text: String, color: Color, size: Vector2, font_size: float = 32) -> Button:
	var b := Button.new()
	b.text = text
	b.size = size
	b.custom_minimum_size = size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", display_font())
	var top := CORAL_TOP
	var edge := CORAL_EDGE
	var mid := CORAL
	if color == SAGE:
		top = SAGE_TOP
		edge = SAGE_EDGE
		mid = SAGE
	elif color == TEAL:
		top = TEAL_TOP
		edge = TEAL_EDGE
		mid = TEAL
	elif color != CORAL:
		mid = color
		edge = darker(color, 0.3)
		top = color.lightened(0.2)
	_grad_btn(b, top, mid, edge, int(size.y / 2.0), 6.0)
	b.add_theme_font_size_override("font_size", int(font_size))
	for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
		b.add_theme_color_override(key, Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.9))
	return b


static func link(text: String, size: Vector2, font_size: float = 16) -> Button:
	var b := Button.new()
	b.text = text
	b.size = size
	b.custom_minimum_size = size
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", display_font())
	b.add_theme_font_size_override("font_size", int(font_size))
	for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(key, MUTED)
	return b


static func circle_button(text: String, color: Color, diameter: float, font_size: float = 44) -> Button:
	return button(text, color, Vector2(diameter, diameter), font_size)


static func ic_button(diameter: float = 44.0) -> Button:
	var d := S(diameter)
	var b := Button.new()
	b.size = Vector2(d, d)
	b.custom_minimum_size = b.size
	b.focus_mode = Control.FOCUS_NONE
	for key in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(key, soft(CREAM, d / 2.0, 6.0))
	return b


static func icon_node(kind: String, color: Color, size: float) -> Node2D:
	var n := Node2D.new()
	n.set_script(preload("res://scripts/icon.gd"))
	n.kind = kind
	n.color = color
	n.size = size
	return n


static func back_button(vp: Vector2, at: Vector2) -> Button:
	var b := ic_button(44.0)
	b.position = at
	var ic := icon_node("back", PLUM, S(22))
	ic.position = b.size / 2.0
	b.add_child(ic)
	return b


static func close_button(at: Vector2) -> Button:
	var b := ic_button(34.0)
	b.position = at
	var ic := icon_node("close", PLUM, S(16))
	ic.position = b.size / 2.0
	b.add_child(ic)
	return b


static func white_circle(text: String, diameter: float, font_size: float = 40) -> Button:
	return ic_button(diameter / u)


static func panel(size: Vector2, color: Color = CREAM, radius: int = 28) -> Panel:
	var p := Panel.new()
	p.size = size
	p.add_theme_stylebox_override("panel", box(color, radius))
	return p


static func card(size: Vector2, radius: float = 26.0) -> Panel:
	var p := Panel.new()
	p.size = size
	p.add_theme_stylebox_override("panel", soft(CREAM, S(radius), 12.0))
	return p


static func title_pill(parent: Node, text: String, center_x: float, y: float) -> void:
	var l := fl(text, S(22))
	var w := S(44.0) + l.get_theme_font("font").get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(S(22))).x
	var p := Panel.new()
	p.size = Vector2(w, S(40))
	p.position = Vector2(center_x - w / 2.0, y)
	p.add_theme_stylebox_override("panel", soft(CREAM, S(20), 5.0))
	parent.add_child(p)
	place_label(p, l, Rect2(0, 0, w, S(40)), HORIZONTAL_ALIGNMENT_CENTER)


static func sheet(parent: Node, vp: Vector2, top: float) -> Panel:
	var p := Panel.new()
	p.size = Vector2(vp.x, vp.y - top + S(80))
	p.position = Vector2(0, top)
	var s := box(CREAM, int(S(34)))
	s.shadow_color = Color(0.29, 0.23, 0.31, 0.18)
	s.shadow_size = int(S(18))
	s.shadow_offset = Vector2(0, -S(6))
	p.add_theme_stylebox_override("panel", s)
	parent.add_child(p)
	return p


static func backdrop(parent: Node, vp: Vector2) -> ColorRect:
	var bg := ColorRect.new()
	bg.color = CREAM2
	bg.position = Vector2(-60, -60)
	bg.size = vp + Vector2(120, 120)
	parent.add_child(bg)
	return bg


static func star_chip(parent: Node, pos: Vector2, count: int) -> void:
	var Star := preload("res://scripts/star.gd")
	var w := S(30) + S(10 + 13 * str(count).length() + 14)
	var chip := Panel.new()
	chip.size = Vector2(w + S(20), S(42))
	chip.position = pos
	chip.add_theme_stylebox_override("panel", soft(CREAM, S(21), 5.0))
	parent.add_child(chip)
	var st := Star.new()
	st.radius = S(12)
	st.position = pos + Vector2(S(22), S(21))
	parent.add_child(st)
	var l := fl(str(count), S(19))
	place_label(parent, l, Rect2(pos + Vector2(S(40), 0), Vector2(w, S(42))))


static func nav_bar(parent: Node, vp: Vector2, active: String, go: Callable) -> void:
	var h := S(84)
	var y := vp.y - h
	var names := ["Home", "Levels", "Rooms"]
	var kinds := ["home", "map", "sofa"]
	for i in 3:
		var on: bool = names[i] == active
		var col: Color = CORAL if on else Color("#9C8A93")
		var cx := vp.x * (0.17 + 0.33 * i)
		var ic := icon_node(kinds[i], col, S(26))
		ic.position = Vector2(cx, y + S(26))
		parent.add_child(ic)
		var l := fl(names[i], S(13), col)
		place_label(parent, l, Rect2(cx - S(50), y + S(42), S(100), S(20)), HORIZONTAL_ALIGNMENT_CENTER)
		if on:
			var bar := Panel.new()
			bar.size = Vector2(S(18), S(3))
			bar.position = Vector2(cx - S(9), y + S(64))
			bar.add_theme_stylebox_override("panel", box(CORAL, int(S(2))))
			parent.add_child(bar)
		var hit := Button.new()
		hit.flat = true
		hit.size = Vector2(S(100), h)
		hit.position = Vector2(cx - S(50), y)
		hit.focus_mode = Control.FOCUS_NONE
		var nm: String = names[i]
		hit.pressed.connect(func():
			if nm != active:
				go.call(nm))
		parent.add_child(hit)


static func toggle(on: bool, at: Vector2, changed: Callable) -> Control:
	var w := S(52)
	var h := S(30)
	var b := Button.new()
	b.size = Vector2(w, h)
	b.position = at
	b.focus_mode = Control.FOCUS_NONE
	b.flat = true
	var track := Panel.new()
	track.size = b.size
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var knob := Panel.new()
	knob.size = Vector2(h - S(6), h - S(6))
	knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	knob.add_theme_stylebox_override("panel", soft(Color.WHITE, (h - S(6)) / 2.0, 3.0))
	b.add_child(track)
	b.add_child(knob)
	var apply := func(v: bool):
		track.add_theme_stylebox_override("panel", box(Color("#5FB07A") if v else Color("#E3D8C6"), int(h / 2.0)))
		knob.position = Vector2((w - h + S(3)) if v else S(3), S(3))
	apply.call(on)
	var state := [on]
	b.pressed.connect(func():
		state[0] = not state[0]
		apply.call(state[0])
		changed.call(state[0]))
	return b


const BLUR := """shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float lod = 3.2;
void fragment() {
	COLOR = textureLod(screen_tex, SCREEN_UV, lod);
}"""


static func blur_layer(parent: Node, vp: Vector2, tint: Color = Color(1, 0.97, 0.92, 0.18)) -> void:
	var r := ColorRect.new()
	r.size = vp
	var sh := Shader.new()
	sh.code = BLUR
	var m := ShaderMaterial.new()
	m.shader = sh
	r.material = m
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	parent.add_child(r)
	var t := ColorRect.new()
	t.size = vp
	t.color = tint
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(t)


static func room(parent: Node, vp: Vector2, rid: String, slots: bool = false, show_all: bool = false) -> Node2D:
	var RV := preload("res://scripts/room_view.gd")
	var bg := ColorRect.new()
	bg.color = FLOOR
	bg.size = vp
	parent.add_child(bg)
	var rv := RV.new()
	rv.show_slots = slots
	rv.show_all = show_all
	parent.add_child(rv)
	rv.setup(rid, u)
	return rv


static func room_thumb(parent: Node, rect: Rect2, rid: String, locked: bool = false) -> Control:
	var RV := preload("res://scripts/room_view.gd")
	var c := Panel.new()
	c.position = rect.position
	c.size = rect.size
	c.clip_contents = true
	c.add_theme_stylebox_override("panel", box(Color("#E3D8C6") if locked else WALL, int(S(12))))
	parent.add_child(c)
	if not locked:
		var rv := RV.new()
		var k := rect.size.x / (390.0 * 0.82)
		rv.position = Vector2(-rect.size.x * 0.08, -250.0 * k)
		c.add_child(rv)
		rv.setup(rid, k)
	else:
		var f := ColorRect.new()
		f.color = Color("#CBBBA4")
		f.position = Vector2(0, rect.size.y * 0.74)
		f.size = Vector2(rect.size.x, rect.size.y)
		c.add_child(f)
	return c

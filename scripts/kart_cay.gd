extends Control
## Ana sayfadaki çay ocağı kartının küçük resmi.

var acik: bool = false:
	set(v):
		acik = v
		queue_redraw()


func _process(_d: float) -> void:
	queue_redraw()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	var w := size.x
	var h := size.y
	draw_polygon(
		PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, h), Vector2(0, h)]),
		PackedColorArray([Color(0.24, 0.14, 0.10), Color(0.24, 0.14, 0.10), Color(0.46, 0.30, 0.19), Color(0.46, 0.30, 0.19)]))
	var n := 8
	var sw := w / float(n)
	for i in range(n):
		var renk := Color(0.80, 0.20, 0.16) if i % 2 == 0 else Color(0.97, 0.93, 0.83)
		draw_rect(Rect2(sw * i, 0, sw, 30), renk)
		var pts := PackedVector2Array()
		for j in range(11):
			var t := PI * float(j) / 10.0
			pts.append(Vector2(sw * i + sw * 0.5 + cos(t) * sw * 0.5, 30 + sin(t) * 12))
		draw_colored_polygon(pts, renk)
	var tb := StyleBoxFlat.new()
	tb.bg_color = Color(0.36, 0.20, 0.10)
	tb.set_corner_radius_all(8)
	tb.border_color = Color(0.91, 0.69, 0.29)
	tb.set_border_width_all(3)
	draw_style_box(tb, Rect2(w * 0.5 - 70, 48, 140, 28))
	draw_string(font, Vector2(w * 0.5 - 70, 69), "ÇAY OCAĞI", HORIZONTAL_ALIGNMENT_CENTER, 140, 19, Color(0.99, 0.88, 0.55))
	draw_rect(Rect2(0, h - 54, w, 54), Color(0.55, 0.36, 0.20))
	draw_rect(Rect2(0, h - 54, w, 7), Color(0.78, 0.56, 0.33))
	var cx := w * 0.5
	var y0 := h - 92.0
	var cam := PackedVector2Array([
		Vector2(cx - 14, y0), Vector2(cx + 14, y0), Vector2(cx + 10, y0 + 18), Vector2(cx + 7, y0 + 27),
		Vector2(cx + 11, y0 + 40), Vector2(cx + 8, y0 + 46), Vector2(cx - 8, y0 + 46), Vector2(cx - 11, y0 + 40),
		Vector2(cx - 7, y0 + 27), Vector2(cx - 10, y0 + 18)])
	draw_colored_polygon(cam, Color(0.88, 0.95, 1.0, 0.35))
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx - 11, y0 + 10), Vector2(cx + 11, y0 + 10), Vector2(cx + 9, y0 + 20), Vector2(cx + 7, y0 + 27),
		Vector2(cx + 11, y0 + 40), Vector2(cx + 8, y0 + 46), Vector2(cx - 8, y0 + 46), Vector2(cx - 11, y0 + 40),
		Vector2(cx - 7, y0 + 27), Vector2(cx - 9, y0 + 20)]), Color(0.78, 0.30, 0.10))
	var kenar := cam.duplicate()
	kenar.append(cam[0])
	draw_polyline(kenar, Color(0.92, 0.98, 1.0, 0.95), 2.5, true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx - 34, h - 46), Vector2(cx + 34, h - 46), Vector2(cx + 27, h - 40), Vector2(cx - 27, h - 40)]), Color(0.96, 0.93, 0.86))
	var t2 := Time.get_ticks_msec() / 1000.0
	for i in range(3):
		var pts2 := PackedVector2Array()
		for j in range(6):
			var f := float(j) / 5.0
			pts2.append(Vector2(cx - 10 + 10 * i + sin(t2 * 2.0 + f * 4.0 + i) * 3.0, y0 - 3 - f * 10))
		draw_polyline(pts2, Color(1, 1, 1, 0.35), 2.5, true)
	var rozet := StyleBoxFlat.new()
	rozet.bg_color = Color(0.20, 0.65, 0.30) if acik else Color(0.55, 0.20, 0.18)
	rozet.set_corner_radius_all(12)
	draw_style_box(rozet, Rect2(w - 82, h - 34, 74, 26))
	draw_string(font, Vector2(w - 82, h - 15), "AÇIK" if acik else "KAPALI", HORIZONTAL_ALIGNMENT_CENTER, 74, 16, Color.WHITE)

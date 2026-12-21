extends Control
## Demlik: 4 kademe (küçük demlik, çift katlı çaydanlık, büyük çaydanlık, semaver).

var tur: int = 0:
	set(v):
		tur = v
		queue_redraw()
var dolum: float = 1.0:
	set(v):
		dolum = v
		queue_redraw()
var demleniyor: float = -1.0:
	set(v):
		demleniyor = v
		queue_redraw()
var akiyor: bool = false:
	set(v):
		akiyor = v
		queue_redraw()
var alt_yazi: String = "":
	set(v):
		alt_yazi = v
		queue_redraw()


func _process(_d: float) -> void:
	if dolum > 0.0 or demleniyor >= 0.0:
		queue_redraw()


func _elips(c: Vector2, rx: float, ry: float, n: int = 32) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(n):
		var t := TAU * float(i) / float(n)
		pts.append(c + Vector2(cos(t) * rx, sin(t) * ry))
	return pts


func _buhar(cx: float, y0: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for i in range(2):
		var pts := PackedVector2Array()
		var bx := cx - 12.0 + 24.0 * i
		for j in range(8):
			var f := float(j) / 7.0
			pts.append(Vector2(bx + sin(t * 2.0 + f * 4.0 + i * 2.0) * 5.0, y0 - f * 22.0))
		draw_polyline(pts, Color(1, 1, 1, 0.30), 3.0, true)


func _draw() -> void:
	var font := ThemeDB.fallback_font
	var cx := size.x * 0.5
	var bos := dolum <= 0.0
	var gri := Color(0.66, 0.70, 0.76) if not bos else Color(0.50, 0.53, 0.58)
	var koyu := Color(0.42, 0.46, 0.54) if not bos else Color(0.33, 0.36, 0.42)
	var sap := Color(0.25, 0.18, 0.15)

	match tur:
		0:
			# küçük tek demlik
			draw_arc(Vector2(cx + 48, 118), 24.0, -PI * 0.5, PI * 0.5, 14, sap, 7.0, true)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 36, 116), Vector2(cx - 70, 84), Vector2(cx - 76, 88), Vector2(cx - 46, 136)]), koyu)
			draw_colored_polygon(_elips(Vector2(cx, 118), 50, 38), koyu)
			draw_colored_polygon(_elips(Vector2(cx - 2, 115), 46, 34), gri)
			draw_colored_polygon(_elips(Vector2(cx, 82), 30, 14), koyu)
			draw_circle(Vector2(cx, 70), 6, sap)
			draw_arc(Vector2(cx - 2, 115), 34.0, PI * 0.95, PI * 1.35, 10, Color(1, 1, 1, 0.45), 4.0, true)
			if dolum > 0.0 or demleniyor >= 0.0:
				_buhar(cx, 62)
		1, 2:
			var olcek := 1.0 if tur == 1 else 1.12
			draw_set_transform(Vector2(cx * (1.0 - olcek), 150.0 * (1.0 - olcek)), 0.0, Vector2(olcek, olcek))
			var yaldiz := Color(0.95, 0.78, 0.30) if tur == 2 else Color(0, 0, 0, 0)
			draw_arc(Vector2(cx + 62, 120), 30.0, -PI * 0.5, PI * 0.5, 16, sap, 8.0, true)
			draw_colored_polygon(PackedVector2Array([
				Vector2(cx - 46, 118), Vector2(cx - 84, 78), Vector2(cx - 90, 82), Vector2(cx - 58, 142)]), koyu)
			draw_colored_polygon(_elips(Vector2(cx, 130), 62, 46), koyu)
			draw_colored_polygon(_elips(Vector2(cx - 2, 127), 58, 42), gri)
			draw_colored_polygon(_elips(Vector2(cx, 66), 40, 30), koyu)
			draw_colored_polygon(_elips(Vector2(cx - 1, 64), 37, 27), gri)
			draw_circle(Vector2(cx, 32), 7, sap)
			draw_arc(Vector2(cx - 2, 127), 44.0, PI * 0.95, PI * 1.35, 10, Color(1, 1, 1, 0.45), 4.0, true)
			if tur == 2:
				draw_arc(Vector2(cx, 130), 62.0, 0.2, PI - 0.2, 24, yaldiz, 4.0, true)
				draw_arc(Vector2(cx, 66), 40.0, 0.3, PI - 0.3, 18, yaldiz, 3.0, true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			if demleniyor >= 0.0:
				draw_arc(Vector2(cx, 66), 46.0, -PI * 0.5, -PI * 0.5 + TAU * demleniyor, 40, Color(1.0, 0.75, 0.25), 6.0, true)
			if dolum > 0.0 or demleniyor >= 0.0:
				_buhar(cx, 22)
		3:
			# semaver
			var pirinc := Color(0.62, 0.42, 0.12) if not bos else Color(0.40, 0.30, 0.15)
			var pirinc_a := Color(0.90, 0.68, 0.24) if not bos else Color(0.55, 0.45, 0.25)
			draw_arc(Vector2(cx - 52, 100), 16.0, PI * 0.5, PI * 1.5, 10, pirinc, 6.0, true)
			draw_arc(Vector2(cx + 52, 100), 16.0, -PI * 0.5, PI * 0.5, 10, pirinc, 6.0, true)
			draw_rect(Rect2(cx - 34, 160, 68, 12), pirinc)
			draw_colored_polygon(_elips(Vector2(cx, 110), 48, 58), pirinc)
			draw_colored_polygon(_elips(Vector2(cx - 3, 107), 43, 53), pirinc_a)
			draw_rect(Rect2(cx - 24, 40, 48, 22), pirinc)
			draw_colored_polygon(_elips(Vector2(cx, 38), 30, 18), koyu)
			draw_colored_polygon(_elips(Vector2(cx - 1, 36), 27, 15), gri)
			draw_circle(Vector2(cx, 20), 6, sap)
			draw_rect(Rect2(cx - 68, 120, 22, 10), sap)
			draw_circle(Vector2(cx - 72, 125), 6, Color(0.85, 0.2, 0.15))
			draw_arc(Vector2(cx - 4, 105), 32.0, PI * 0.95, PI * 1.4, 10, Color(1, 1, 1, 0.45), 4.0, true)
			if demleniyor >= 0.0:
				draw_arc(Vector2(cx, 38), 36.0, -PI * 0.5, -PI * 0.5 + TAU * demleniyor, 40, Color(1.0, 0.85, 0.35), 6.0, true)
			if dolum > 0.0 or demleniyor >= 0.0:
				_buhar(cx, 12)
	if akiyor:
		draw_circle(Vector2(cx - 86, 92), 5, Color(0.42, 0.10, 0.05))

	# doluluk göstergesi
	var bw := 168.0
	var bx0 := cx - bw * 0.5
	var by := 172.0
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.14, 0.09, 0.07)
	bg.set_corner_radius_all(11)
	bg.border_color = Color(0.91, 0.69, 0.29)
	bg.set_border_width_all(2)
	draw_style_box(bg, Rect2(bx0, by, bw, 26))
	if dolum > 0.01:
		var fl := StyleBoxFlat.new()
		fl.bg_color = Color(0.85, 0.25, 0.20) if dolum < 0.2 else (Color(0.95, 0.60, 0.15) if dolum < 0.4 else Color(0.97, 0.72, 0.25))
		fl.set_corner_radius_all(9)
		draw_style_box(fl, Rect2(bx0 + 3, by + 3, maxf(14.0, (bw - 6.0) * dolum), 20))
	draw_string(font, Vector2(bx0, by + 20), "DEMLİK %%%d" % int(round(dolum * 100.0)), HORIZONTAL_ALIGNMENT_CENTER, bw, 16, Color.WHITE)
	if alt_yazi != "":
		draw_string(font, Vector2(bx0, by + 46), alt_yazi, HORIZONTAL_ALIGNMENT_CENTER, bw, 16, Color(0.95, 0.88, 0.70))

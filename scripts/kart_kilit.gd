extends Control
## Henüz açılmamış dükkanlar için kilitli kart görseli.

func _draw() -> void:
	var font := ThemeDB.fallback_font
	var w := size.x
	var h := size.y
	draw_polygon(
		PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, h), Vector2(0, h)]),
		PackedColorArray([Color(0.20, 0.17, 0.16), Color(0.20, 0.17, 0.16), Color(0.30, 0.26, 0.24), Color(0.30, 0.26, 0.24)]))
	# silüet dükkan
	draw_rect(Rect2(w * 0.5 - 70, h * 0.5 - 20, 140, 90), Color(0.15, 0.13, 0.12))
	draw_rect(Rect2(w * 0.5 - 80, h * 0.5 - 40, 160, 24), Color(0.12, 0.10, 0.10))
	# asma kilit
	var cx := w * 0.5
	var cy := h * 0.5 + 10
	draw_arc(Vector2(cx, cy - 8), 18.0, PI, TAU, 16, Color(0.78, 0.74, 0.70), 7.0, true)
	draw_rect(Rect2(cx - 26, cy - 8, 52, 40), Color(0.78, 0.74, 0.70))
	draw_circle(Vector2(cx, cy + 10), 6, Color(0.25, 0.20, 0.18))
	draw_string(font, Vector2(0, h - 14), "YAKINDA", HORIZONTAL_ALIGNMENT_CENTER, w, 20, Color(0.80, 0.72, 0.60))

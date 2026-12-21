extends Control
## Basit çizgi grafik (altın fiyatı için).

var veri: Array = []


func _draw() -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.08, 0.06, 0.05)
	bg.set_corner_radius_all(10)
	draw_style_box(bg, Rect2(Vector2.ZERO, size))
	if veri.size() < 2:
		return
	var mn: float = veri.min()
	var mx: float = veri.max()
	if mx - mn < 1.0:
		mx = mn + 1.0
	var pts := PackedVector2Array()
	for i in range(veri.size()):
		var x := 12.0 + (size.x - 24.0) * float(i) / float(veri.size() - 1)
		var y := size.y - 14.0 - (size.y - 28.0) * (float(veri[i]) - mn) / (mx - mn)
		pts.append(Vector2(x, y))
	draw_polyline(pts, Color(0.99, 0.84, 0.42), 3.0, true)
	draw_circle(pts[pts.size() - 1], 6.0, Color(1.0, 0.95, 0.6))
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(8, 16), "%.0f" % mx, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.7, 0.65, 0.55))
	draw_string(font, Vector2(8, size.y - 4), "%.0f" % mn, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.7, 0.65, 0.55))

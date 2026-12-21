extends Control
## Ana sayfadaki manav kartının küçük resmi.

const UrunS := preload("res://scripts/urun_ciz.gd")

var acik: bool = false
var kilitli: bool = false


func _process(_d: float) -> void:
	queue_redraw()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	var w := size.x
	var h := size.y
	draw_polygon(
		PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, h), Vector2(0, h)]),
		PackedColorArray([Color(0.16, 0.22, 0.16), Color(0.16, 0.22, 0.16), Color(0.32, 0.40, 0.26), Color(0.32, 0.40, 0.26)]))
	var n := 8
	var sw := w / float(n)
	for i in range(n):
		var renk := Color(0.20, 0.55, 0.25) if i % 2 == 0 else Color(0.97, 0.95, 0.85)
		draw_rect(Rect2(sw * i, 0, sw, 30), renk)
		var pts := PackedVector2Array()
		for j in range(11):
			var t := PI * float(j) / 10.0
			pts.append(Vector2(sw * i + sw * 0.5 + cos(t) * sw * 0.5, 30 + sin(t) * 12))
		draw_colored_polygon(pts, renk)
	var tb := StyleBoxFlat.new()
	tb.bg_color = Color(0.22, 0.34, 0.16)
	tb.set_corner_radius_all(8)
	tb.border_color = Color(0.95, 0.85, 0.40)
	tb.set_border_width_all(3)
	draw_style_box(tb, Rect2(w * 0.5 - 70, 48, 140, 28))
	draw_string(font, Vector2(w * 0.5 - 70, 69), "MANAV", HORIZONTAL_ALIGNMENT_CENTER, 140, 19, Color(0.99, 0.92, 0.55))
	# tezgah + kasalar
	draw_rect(Rect2(0, h - 62, w, 62), Color(0.50, 0.36, 0.20))
	draw_rect(Rect2(0, h - 62, w, 7), Color(0.72, 0.55, 0.32))
	var ids := ["domates", "elma", "portakal", "muz"]
	for i in range(4):
		var cx := w * (0.14 + 0.24 * i)
		draw_rect(Rect2(cx - 28, h - 50, 56, 34), Color(0.40, 0.26, 0.13))
		draw_rect(Rect2(cx - 28, h - 50, 56, 5), Color(0.60, 0.42, 0.22))
		UrunS.yigin(self, ids[i], Vector2(cx, h - 62), 0.9)
	if kilitli:
		draw_rect(Rect2(0, 0, w, h), Color(0, 0, 0, 0.58))
		var cx2 := w * 0.5
		var cy := h * 0.5
		draw_arc(Vector2(cx2, cy - 10), 17.0, PI, TAU, 16, Color(0.85, 0.80, 0.72), 7.0, true)
		draw_rect(Rect2(cx2 - 25, cy - 10, 50, 38), Color(0.85, 0.80, 0.72))
		draw_circle(Vector2(cx2, cy + 7), 6, Color(0.25, 0.20, 0.18))
	else:
		var rozet := StyleBoxFlat.new()
		rozet.bg_color = Color(0.20, 0.65, 0.30) if acik else Color(0.55, 0.20, 0.18)
		rozet.set_corner_radius_all(12)
		draw_style_box(rozet, Rect2(w - 82, h - 34, 74, 26))
		draw_string(font, Vector2(w - 82, h - 15), "AÇIK" if acik else "KAPALI", HORIZONTAL_ALIGNMENT_CENTER, 74, 16, Color.WHITE)

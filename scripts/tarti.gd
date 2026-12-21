extends Control
## Terazi: kadran, iğne, hedef aralığı ve sayısal ekran.

var agirlik: float = 0.0
var hedef: float = 0.0
var tol: float = 0.15
var urun_ad: String = ""
var tutar: float = 0.0
var durum_metin: String = ""

const MAKS := 5.0
const A0 := PI * 0.85          # sol uç açısı
const A1 := PI * 2.15          # sağ uç açısı


func _process(_d: float) -> void:
	queue_redraw()


func _aci(kg: float) -> float:
	return lerpf(A0, A1, clampf(kg / MAKS, 0.0, 1.0))


func _draw() -> void:
	var font := ThemeDB.fallback_font
	var w := size.x
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.12, 0.09, 0.07, 0.92)
	panel.set_corner_radius_all(18)
	panel.border_color = Color(0.91, 0.69, 0.29)
	panel.set_border_width_all(3)
	draw_style_box(panel, Rect2(Vector2.ZERO, size))

	var c := Vector2(w * 0.5, 120)
	var r := 88.0
	# kadran zemini
	var zemin := PackedVector2Array()
	for i in range(41):
		var a := lerpf(A0, A1, float(i) / 40.0)
		zemin.append(c + Vector2(cos(a), sin(a)) * (r + 8))
	zemin.append(c)
	draw_colored_polygon(zemin, Color(0.93, 0.90, 0.82))
	# hedef aralığı
	if hedef > 0.0:
		draw_arc(c, r - 6, _aci(maxf(0.0, hedef - tol)), _aci(minf(MAKS, hedef + tol)), 16, Color(0.25, 0.75, 0.30), 14.0, true)
	# çentikler
	for k in range(0, 11):
		var kg := float(k) * 0.5
		var a2 := _aci(kg)
		var uzun := k % 2 == 0
		draw_line(c + Vector2(cos(a2), sin(a2)) * (r - (14 if uzun else 8)), c + Vector2(cos(a2), sin(a2)) * r, Color(0.2, 0.15, 0.1), 3.0 if uzun else 1.5)
		if uzun:
			var yer := c + Vector2(cos(a2), sin(a2)) * (r - 26) - Vector2(5, -5)
			yer.y = clampf(yer.y, 14.0, 220.0)
			draw_string(font, yer, str(int(kg)), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.2, 0.15, 0.1))
	# iğne
	var ai := _aci(agirlik)
	draw_line(c, c + Vector2(cos(ai), sin(ai)) * (r - 4), Color(0.85, 0.15, 0.10), 4.0, true)
	draw_circle(c, 8.0, Color(0.25, 0.18, 0.12))
	# sayısal ekran
	var ekran := StyleBoxFlat.new()
	ekran.bg_color = Color(0.05, 0.10, 0.06)
	ekran.set_corner_radius_all(10)
	ekran.border_color = Color(0.3, 0.5, 0.3)
	ekran.set_border_width_all(2)
	draw_style_box(ekran, Rect2(14, 160, w - 28, 54))
	var yakin := hedef > 0.0 and absf(agirlik - hedef) <= tol
	draw_string(font, Vector2(14, 198), "%.2f kg" % agirlik, HORIZONTAL_ALIGNMENT_CENTER, w - 28, 34, Color(0.5, 1.0, 0.5) if yakin else Color(0.95, 0.95, 0.80))
	# bilgi
	if hedef > 0.0:
		draw_string(font, Vector2(8, 240), "İSTENEN: %.1f kg" % hedef, HORIZONTAL_ALIGNMENT_CENTER, w - 16, 19, Color(0.99, 0.84, 0.42))
		draw_string(font, Vector2(8, 262), "tolerans ± %.2f kg" % tol, HORIZONTAL_ALIGNMENT_CENTER, w - 16, 15, Color(0.8, 0.72, 0.6))
	else:
		draw_string(font, Vector2(8, 248), "Müşteri bekleniyor", HORIZONTAL_ALIGNMENT_CENTER, w - 16, 17, Color(0.8, 0.72, 0.6))
	if urun_ad != "":
		draw_string(font, Vector2(8, 292), urun_ad, HORIZONTAL_ALIGNMENT_CENTER, w - 16, 22, Color(1.0, 0.93, 0.75))
		draw_string(font, Vector2(8, 316), "Tutar: %d TL" % int(round(tutar)), HORIZONTAL_ALIGNMENT_CENTER, w - 16, 19, Color(0.55, 1.0, 0.55) if yakin else Color(0.85, 0.8, 0.7))
	if durum_metin != "":
		draw_string(font, Vector2(8, size.y - 10), durum_metin, HORIZONTAL_ALIGNMENT_CENTER, w - 16, 14, Color(1.0, 0.85, 0.5))

extends Control
## Dükkanın arka planı: duvar, tente, tabela, tezgah.

const GunS := preload("res://scripts/gunisigi.gd")

const W := 720.0
const TENTE_Y := 100.0
const TEZGAH_Y := 590.0
const ALT_PANEL_Y := 1000.0

var gun_orani: float = 0.0:      # 0 = sabah, 1 = akşam kapanışı
	set(v):
		gun_orani = v
		queue_redraw()
var tema: int = 0:               # 0 = çay ocağı, 1 = manav
	set(v):
		tema = v
		queue_redraw()


func _draw() -> void:
	var font := ThemeDB.fallback_font

	# duvar (üstten alta geçişli)
	draw_polygon(
		PackedVector2Array([Vector2(0, 0), Vector2(W, 0), Vector2(W, TEZGAH_Y), Vector2(0, TEZGAH_Y)]),
		PackedColorArray([Color(0.24, 0.14, 0.10), Color(0.24, 0.14, 0.10), Color(0.46, 0.30, 0.19), Color(0.46, 0.30, 0.19)]) if tema == 0 else PackedColorArray([Color(0.14, 0.20, 0.13), Color(0.14, 0.20, 0.13), Color(0.30, 0.38, 0.24), Color(0.30, 0.38, 0.24)])
	)
	# ahşap lambri çizgileri
	var x := 0.0
	while x < W:
		draw_line(Vector2(x, 262), Vector2(x, TEZGAH_Y), Color(0, 0, 0, 0.10), 2.0)
		x += 60.0
	# v0.7: pencerelerden gökyüzü (gündüz-gece)
	for px in [24.0, 586.0]:
		var pen := Rect2(px, 300, 110, 130)
		GunS.gok_ciz(self, pen, gun_orani, Time.get_ticks_msec() / 1000.0)
		draw_rect(pen, Color(0.30, 0.18, 0.10), false, 7.0)
		draw_line(Vector2(px + 55, 300), Vector2(px + 55, 430), Color(0.30, 0.18, 0.10), 4)

	# üst bar zemini
	draw_rect(Rect2(0, 0, W, TENTE_Y), Color(0.12, 0.07, 0.05))
	draw_line(Vector2(0, TENTE_Y - 2), Vector2(W, TENTE_Y - 2), Color(0.91, 0.69, 0.29), 3.0)

	# tente
	var seritler := 12
	var sw := W / float(seritler)
	for i in range(seritler):
		var renk1 := Color(0.80, 0.20, 0.16) if tema == 0 else Color(0.18, 0.55, 0.24)
		var renk := renk1 if i % 2 == 0 else Color(0.97, 0.93, 0.83)
		var sx := sw * i
		draw_rect(Rect2(sx, TENTE_Y, sw, 70), renk)
		var pts := PackedVector2Array()
		for j in range(13):
			var t := PI * float(j) / 12.0
			pts.append(Vector2(sx + sw * 0.5 + cos(t) * sw * 0.5, TENTE_Y + 70 + sin(t) * 24))
		draw_colored_polygon(pts, renk)
	# tente gölgesi
	draw_rect(Rect2(0, TENTE_Y + 94, W, 14), Color(0, 0, 0, 0.12))

	# tabela
	draw_line(Vector2(170, TENTE_Y + 90), Vector2(170, 206), Color(0.25, 0.17, 0.10), 4.0)
	draw_line(Vector2(550, TENTE_Y + 90), Vector2(550, 206), Color(0.25, 0.17, 0.10), 4.0)
	var tabela := StyleBoxFlat.new()
	tabela.bg_color = Color(0.36, 0.20, 0.10)
	tabela.set_corner_radius_all(14)
	tabela.border_color = Color(0.91, 0.69, 0.29)
	tabela.set_border_width_all(4)
	tabela.shadow_color = Color(0, 0, 0, 0.4)
	tabela.shadow_size = 8
	tabela.shadow_offset = Vector2(0, 5)
	draw_style_box(tabela, Rect2(100, 204, 520, 64))
	draw_string(font, Vector2(100, 248), "S.B İMPARATORLUĞU" if tema == 0 else "S.B MANAV", HORIZONTAL_ALIGNMENT_CENTER, 520, 36, Color(0.99, 0.88, 0.55))

	# tezgah üstü
	draw_polygon(
		PackedVector2Array([Vector2(0, TEZGAH_Y), Vector2(W, TEZGAH_Y), Vector2(W, ALT_PANEL_Y), Vector2(0, ALT_PANEL_Y)]),
		PackedColorArray([Color(0.62, 0.40, 0.22), Color(0.62, 0.40, 0.22), Color(0.45, 0.28, 0.15), Color(0.45, 0.28, 0.15)])
	)
	draw_rect(Rect2(0, TEZGAH_Y, W, 14), Color(0.78, 0.56, 0.33))
	draw_rect(Rect2(0, TEZGAH_Y + 14, W, 6), Color(0, 0, 0, 0.25))
	var y := TEZGAH_Y + 70.0
	while y < ALT_PANEL_Y:
		draw_line(Vector2(0, y), Vector2(W, y), Color(0, 0, 0, 0.10), 2.0)
		y += 70.0

	# alt panel
	draw_rect(Rect2(0, ALT_PANEL_Y, W, 1280.0 - ALT_PANEL_Y), Color(0.16, 0.09, 0.06))
	draw_rect(Rect2(0, ALT_PANEL_Y, W, 5), Color(0.91, 0.69, 0.29))

	# akşam ışığı (duvar bölgesi)
	var turuncu := clampf((gun_orani - 0.5) / 0.35, 0.0, 1.0) * 0.22
	var lacivert := clampf((gun_orani - 0.75) / 0.25, 0.0, 1.0) * 0.42
	if turuncu > 0.005:
		draw_rect(Rect2(0, TENTE_Y, W, TEZGAH_Y - TENTE_Y), Color(1.0, 0.50, 0.15, turuncu))
	if lacivert > 0.005:
		draw_rect(Rect2(0, TENTE_Y, W, TEZGAH_Y - TENTE_Y), Color(0.08, 0.06, 0.30, lacivert))
		# akşam lambaları yanar
		for k in range(3):
			var lx := 180.0 + k * 180.0
			draw_circle(Vector2(lx, TENTE_Y + 150), 70, Color(1.0, 0.80, 0.40, lacivert * 0.35))
			draw_circle(Vector2(lx, TENTE_Y + 148), 12, Color(1.0, 0.92, 0.6, minf(1.0, lacivert * 2.2)))
